from __future__ import annotations

import json
import math
import os
import random
import re
from dataclasses import dataclass, field
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from typing import Any
from urllib.parse import parse_qs, urlparse


ROOT = Path(__file__).resolve().parent
WEB_ROOT = ROOT / "web"
SQL_PATH = ROOT / "backend_recommendation_system_complete.sql"
CJK_RE = re.compile(r"[\u3400-\u9fff]")


def split_sql_statements(sql: str) -> list[str]:
    statements: list[str] = []
    start = 0
    in_quote = False
    i = 0
    while i < len(sql):
        ch = sql[i]
        if ch == "'":
            if in_quote and i + 1 < len(sql) and sql[i + 1] == "'":
                i += 2
                continue
            in_quote = not in_quote
        elif ch == ";" and not in_quote:
            statement = sql[start : i + 1].strip()
            if statement:
                statements.append(statement)
            start = i + 1
        i += 1
    return statements


def split_value_tuples(values_sql: str) -> list[str]:
    tuples: list[str] = []
    in_quote = False
    depth = 0
    start: int | None = None
    i = 0
    while i < len(values_sql):
        ch = values_sql[i]
        if ch == "'":
            if in_quote and i + 1 < len(values_sql) and values_sql[i + 1] == "'":
                i += 2
                continue
            in_quote = not in_quote
        elif not in_quote:
            if ch == "(":
                if depth == 0:
                    start = i + 1
                depth += 1
            elif ch == ")":
                depth -= 1
                if depth == 0 and start is not None:
                    tuples.append(values_sql[start:i])
                    start = None
        i += 1
    return tuples


def split_tuple_values(tuple_sql: str) -> list[Any]:
    values: list[str] = []
    current: list[str] = []
    in_quote = False
    i = 0
    while i < len(tuple_sql):
        ch = tuple_sql[i]
        if ch == "'":
            if in_quote and i + 1 < len(tuple_sql) and tuple_sql[i + 1] == "'":
                current.append("''")
                i += 2
                continue
            in_quote = not in_quote
            current.append(ch)
        elif ch == "," and not in_quote:
            values.append("".join(current).strip())
            current = []
        else:
            current.append(ch)
        i += 1
    values.append("".join(current).strip())
    return [parse_sql_literal(v) for v in values]


def parse_sql_literal(raw: str) -> Any:
    value = raw.strip()
    if value.upper() == "NULL":
        return None
    if len(value) >= 2 and value[0] == "'" and value[-1] == "'":
        return value[1:-1].replace("''", "'").replace("\\\\", "\\")
    if re.fullmatch(r"-?\d+", value):
        return int(value)
    if re.fullmatch(r"-?\d+\.\d+", value):
        return float(value)
    return value


def extract_insert_rows(sql: str, table: str) -> list[dict[str, Any]]:
    rows: list[dict[str, Any]] = []
    for statement in split_sql_statements(sql):
        match = re.search(
            rf"\bINSERT\s+(?:IGNORE\s+)?INTO\s+{re.escape(table)}\s*\((.*?)\)\s*VALUES\s*(.*);$",
            statement,
            re.IGNORECASE | re.DOTALL,
        )
        if not match:
            continue
        columns = [c.strip().strip("`") for c in match.group(1).split(",")]
        for tuple_sql in split_value_tuples(match.group(2)):
            values = split_tuple_values(tuple_sql)
            if len(values) == len(columns):
                rows.append(dict(zip(columns, values)))
    return rows


def safe_float(value: Any, default: float = 0.0) -> float:
    try:
        if value is None:
            return default
        f = float(value)
        if math.isnan(f):
            return default
        return f
    except (TypeError, ValueError):
        return default


def excerpt(value: Any, limit: int = 260) -> str:
    text = re.sub(r"\s+", " ", str(value or "")).strip()
    if len(text) <= limit:
        return text
    return text[: limit - 1].rstrip() + "..."


def display_text(value: Any, fallback: str = "") -> str:
    text = re.sub(r"\s+", " ", str(value or "")).strip()
    if not CJK_RE.search(text):
        return text or fallback
    text = CJK_RE.sub("", text)
    text = re.sub(r"\s+", " ", text)
    text = text.strip(" -:;|/、，。,.()[]")
    return text or fallback


@dataclass
class DataStore:
    users: list[dict[str, Any]] = field(default_factory=list)
    passwords: dict[str, str] = field(default_factory=dict)
    content_types: list[dict[str, Any]] = field(default_factory=list)
    data_sources: dict[int, dict[str, Any]] = field(default_factory=dict)
    mbti: dict[int, dict[str, Any]] = field(default_factory=dict)
    zodiac: dict[int, dict[str, Any]] = field(default_factory=dict)
    tags: dict[int, dict[str, Any]] = field(default_factory=dict)
    mbti_tag: dict[int, dict[int, float]] = field(default_factory=dict)
    zodiac_tag: dict[int, dict[int, float]] = field(default_factory=dict)
    content: dict[int, dict[str, Any]] = field(default_factory=dict)
    content_tags: dict[int, dict[int, float]] = field(default_factory=dict)
    behaviors: list[dict[str, Any]] = field(default_factory=list)
    sessions: dict[tuple[int, int | None], dict[str, Any]] = field(default_factory=dict)

    @classmethod
    def from_sql(cls, sql_path: Path) -> "DataStore":
        if not sql_path.exists():
            raise FileNotFoundError(f"Missing SQL file: {sql_path}")
        full_sql = sql_path.read_text(encoding="utf-8")
        data_sql = full_sql.split("-- 12. Backend recommendation algorithm layer")[0]
        store = cls()

        for row in extract_insert_rows(data_sql, "content_types"):
            store.content_types.append(
                {"type_id": int(row["type_id"]), "type_name": str(row["type_name"])}
            )

        for row in extract_insert_rows(data_sql, "data_source"):
            source_id = int(row["source_id"])
            store.data_sources[source_id] = {
                "source_id": source_id,
                "source_name": row.get("source_name"),
                "description": row.get("description"),
            }

        for row in extract_insert_rows(data_sql, "mbti"):
            mbti_id = int(row["mbti_id"])
            store.mbti[mbti_id] = {
                "mbti_id": mbti_id,
                "mbti_code": row.get("mbti_code"),
                "description": row.get("description"),
            }

        for row in extract_insert_rows(data_sql, "zodiac"):
            zodiac_id = int(row["zodiac_id"])
            store.zodiac[zodiac_id] = {
                "zodiac_id": zodiac_id,
                "zodiac_name": row.get("zodiac_name"),
                "element": row.get("element"),
                "description": row.get("description"),
            }

        for row in extract_insert_rows(data_sql, "tags"):
            tag_id = int(row["tag_id"])
            store.tags[tag_id] = {
                "tag_id": tag_id,
                "tag_name": row.get("tag_name"),
                "chinese_name": row.get("chinese_name"),
                "category_id": row.get("category_id"),
            }

        for row in extract_insert_rows(data_sql, "mbti_tag"):
            store.mbti_tag.setdefault(int(row["mbti_id"]), {})[int(row["tag_id"])] = safe_float(
                row["weight"]
            )

        for row in extract_insert_rows(data_sql, "zodiac_tag"):
            store.zodiac_tag.setdefault(int(row["zodiac_id"]), {})[int(row["tag_id"])] = safe_float(
                row["weight"]
            )

        user_id = 1
        for row in extract_insert_rows(data_sql, "users"):
            username = str(row.get("username") or f"user_{user_id}")
            store.users.append(
                {
                    "user_id": int(row.get("user_id") or user_id),
                    "username": username,
                    "email": row.get("email"),
                    "mbti_id": int(row.get("mbti_id") or 0),
                    "zodiac_id": int(row.get("zodiac_id") or 0),
                }
            )
            store.passwords[username.lower()] = "123456"
            user_id += 1

        for username, email, mbti_id, zodiac_id in (
            ("demo_infj_scorpio", "infj.scorpio@example.com", 5, 8),
            ("demo_enfp_leo", "enfp.leo@example.com", 8, 5),
        ):
            if not any(u["username"] == username for u in store.users):
                store.users.append(
                    {
                        "user_id": max((u["user_id"] for u in store.users), default=0) + 1,
                        "username": username,
                        "email": email,
                        "mbti_id": mbti_id,
                        "zodiac_id": zodiac_id,
                    }
                )
                store.passwords[username.lower()] = "123456"

        for row in extract_insert_rows(data_sql, "content"):
            content_id = int(row["content_id"])
            store.content[content_id] = {
                "content_id": content_id,
                "title": row.get("title") or "",
                "original_title": row.get("original_title") or "",
                "type_id": int(row.get("type_id") or 0),
                "source_id": int(row.get("source_id") or 0),
                "release_date": row.get("release_date"),
                "rating": safe_float(row.get("rating")),
                "popularity": safe_float(row.get("popularity")),
                "description": row.get("description") or "",
            }

        for row in extract_insert_rows(data_sql, "content_tag"):
            content_id = int(row["content_id"])
            tag_id = int(row["tag_id"])
            store.content_tags.setdefault(content_id, {})[tag_id] = safe_float(
                row.get("tag_weight"), 1.0
            )

        behavior_id = 1
        for row in extract_insert_rows(data_sql, "user_behavior"):
            if str(row.get("user_id", "")).startswith("p_"):
                continue
            store.behaviors.append(
                {
                    "behavior_id": behavior_id,
                    "user_id": int(row["user_id"]),
                    "content_id": int(row["content_id"]),
                    "behavior_type": row["behavior_type"],
                    "duration": row.get("duration"),
                }
            )
            behavior_id += 1

        return store

    def stats(self) -> dict[str, int]:
        return {
            "content": len(self.content),
            "movies": sum(1 for c in self.content.values() if c["type_id"] == 1),
            "anime": sum(1 for c in self.content.values() if c["type_id"] == 2),
            "games": sum(1 for c in self.content.values() if c["type_id"] == 3),
            "tags": len(self.tags),
            "behaviors": len(self.behaviors),
        }

    def enrich_user(self, user: dict[str, Any]) -> dict[str, Any]:
        mbti = self.mbti.get(user["mbti_id"], {})
        zodiac = self.zodiac.get(user["zodiac_id"], {})
        activity = self.user_activity(user["user_id"])
        return {
            **user,
            "mbti_code": mbti.get("mbti_code") or str(user["mbti_id"]),
            "mbti_description": mbti.get("description") or "",
            "zodiac_name": zodiac.get("zodiac_name") or str(user["zodiac_id"]),
            "zodiac_element": zodiac.get("element") or "",
            "zodiac_description": zodiac.get("description") or "",
            "behavior_count": sum(1 for b in self.behaviors if b["user_id"] == user["user_id"]),
            "favorite_count": sum(
                1
                for b in self.behaviors
                if b["user_id"] == user["user_id"] and b["behavior_type"] == "favorite"
            ),
            **activity,
        }

    def user_by_id(self, user_id: int) -> dict[str, Any] | None:
        return next((u for u in self.users if u["user_id"] == user_id), None)

    def user_by_login(self, login: str) -> dict[str, Any] | None:
        needle = login.strip().lower()
        return next(
            (
                u
                for u in self.users
                if str(u.get("username", "")).lower() == needle
                or str(u.get("email", "")).lower() == needle
            ),
            None,
        )

    def public_tags(self, limit: int = 60) -> list[dict[str, Any]]:
        tag_weights: dict[int, float] = {}
        for tags in self.content_tags.values():
            for tag_id, weight in tags.items():
                tag_weights[tag_id] = tag_weights.get(tag_id, 0.0) + safe_float(weight)
        ranked = sorted(tag_weights, key=lambda tag_id: (-tag_weights[tag_id], tag_id))[:limit]
        return [
            {
                "tag_id": tag_id,
                "tag_name": self.tags.get(tag_id, {}).get("tag_name") or f"Tag {tag_id}",
                "chinese_name": self.tags.get(tag_id, {}).get("chinese_name") or "",
                "weight": round(tag_weights[tag_id], 2),
            }
            for tag_id in ranked
        ]

    def tags_for_content(self, content_id: int, limit: int = 6) -> list[dict[str, Any]]:
        rows = []
        for tag_id, weight in sorted(
            self.content_tags.get(content_id, {}).items(), key=lambda item: -item[1]
        )[:limit]:
            tag = self.tags.get(tag_id, {})
            rows.append(
                {
                    "tag_id": tag_id,
                    "name": tag.get("tag_name") or f"Tag {tag_id}",
                    "cn": tag.get("chinese_name") or "",
                    "weight": round(weight, 3),
                }
            )
        return rows

    def login(self, login: str, password: str) -> dict[str, Any]:
        if not login.strip() or not password.strip():
            raise ValueError("Please enter a username and password")
        user = self.user_by_login(login)
        if not user:
            raise ValueError("Account not found. Check your login or register a new account.")
        expected = self.passwords.get(str(user["username"]).lower(), "123456")
        if password != expected:
            raise ValueError("Incorrect username or password")
        return self.enrich_user(user)

    def register(
        self,
        username: str,
        email: str,
        password: str,
        mbti_id: int,
        zodiac_id: int,
    ) -> dict[str, Any]:
        username = username.strip()
        email = email.strip()
        if not username or not password:
            raise ValueError("Please enter a username and password")
        if self.user_by_login(username) or (email and self.user_by_login(email)):
            raise ValueError("Account already exists. Please log in instead.")
        if mbti_id not in self.mbti:
            mbti_id = 5
        if zodiac_id not in self.zodiac:
            zodiac_id = 8

        user = {
            "user_id": max((u["user_id"] for u in self.users), default=0) + 1,
            "username": username,
            "email": email or f"{username}@example.com",
            "mbti_id": mbti_id,
            "zodiac_id": zodiac_id,
        }
        self.users.append(user)
        self.passwords[username.lower()] = password
        self.sessions.clear()
        return self.enrich_user(user)

    def update_user_profile(self, user_id: int, mbti_id: int, zodiac_id: int) -> dict[str, Any]:
        user = self.user_by_id(user_id)
        if not user:
            raise ValueError("unknown user_id")
        if mbti_id not in self.mbti:
            raise ValueError("Please choose a valid MBTI")
        if zodiac_id not in self.zodiac:
            raise ValueError("Please choose a valid zodiac sign")
        user["mbti_id"] = mbti_id
        user["zodiac_id"] = zodiac_id
        self.sessions.clear()
        return self.enrich_user(user)

    def base_preferences(self, user: dict[str, Any]) -> dict[int, float]:
        prefs: dict[int, float] = {}
        for source in (self.mbti_tag.get(user["mbti_id"], {}), self.zodiac_tag.get(user["zodiac_id"], {})):
            for tag_id, weight in source.items():
                prefs[tag_id] = prefs.get(tag_id, 0.0) + weight
        return prefs

    def behavior_score(self, behavior: dict[str, Any]) -> float:
        score = {"view": 1.0, "like": 2.0, "favorite": 3.0}.get(
            str(behavior.get("behavior_type")), 0.5
        )
        duration = safe_float(behavior.get("duration"))
        if duration >= 600:
            score += 1.0
        elif duration >= 300:
            score += 0.5
        return score

    def user_activity(self, user_id: int) -> dict[str, Any]:
        score = sum(self.behavior_score(behavior) for behavior in self.behaviors if behavior["user_id"] == user_id)
        return {
            "activity_score": round(score, 1),
            "activity_level": max(1, min(99, int(score // 5) + 1)),
        }

    def personal_tag_scores(self, user_id: int) -> dict[int, float]:
        raw: dict[int, float] = {}
        for behavior in self.behaviors:
            if behavior["user_id"] != user_id:
                continue
            b_score = self.behavior_score(behavior)
            for tag_id, tag_weight in self.content_tags.get(behavior["content_id"], {}).items():
                raw[tag_id] = raw.get(tag_id, 0.0) + b_score * tag_weight
        max_score = max(raw.values(), default=0.0)
        if max_score <= 0:
            return {}
        return {tag_id: score / max_score * 10 for tag_id, score in raw.items()}

    def interest_distribution(self, user_id: int, limit: int = 5) -> dict[str, Any]:
        user = self.user_by_id(user_id) or self.users[0]
        raw: dict[int, float] = {}
        behavior_count = 0
        for behavior in self.behaviors:
            if behavior["user_id"] != user["user_id"]:
                continue
            behavior_count += 1
            b_score = self.behavior_score(behavior)
            for tag_id, tag_weight in self.content_tags.get(behavior["content_id"], {}).items():
                raw[tag_id] = raw.get(tag_id, 0.0) + b_score * tag_weight

        source = "behavior"
        if not raw:
            raw = self.base_preferences(user)
            source = "profile"

        ranked = sorted(raw.items(), key=lambda item: (-item[1], item[0]))
        top = ranked[:limit]
        other_value = sum(value for _, value in ranked[limit:])
        rows = [
            {
                "tag_id": tag_id,
                "label": self.tags.get(tag_id, {}).get("tag_name") or f"Tag {tag_id}",
                "value": round(value, 3),
            }
            for tag_id, value in top
        ]
        if other_value > 0:
            rows.append({"tag_id": None, "label": "Other", "value": round(other_value, 3)})

        total = sum(row["value"] for row in rows) or 1
        running = 0
        for index, row in enumerate(rows):
            if index == len(rows) - 1:
                row["percent"] = max(0, 100 - running)
            else:
                row["percent"] = max(1, round(row["value"] / total * 100))
                running += row["percent"]
        return {"source": source, "behavior_count": behavior_count, "rows": rows}

    def group_content_scores(self, user: dict[str, Any]) -> dict[int, float]:
        raw: dict[int, float] = {}
        for behavior in self.behaviors:
            other = self.user_by_id(behavior["user_id"])
            if not other:
                continue
            if other["mbti_id"] == user["mbti_id"] and other["zodiac_id"] == user["zodiac_id"]:
                content_id = behavior["content_id"]
                raw[content_id] = raw.get(content_id, 0.0) + self.behavior_score(behavior)
        max_score = max(raw.values(), default=0.0)
        if max_score <= 0:
            return {}
        return {content_id: score / max_score * 10 for content_id, score in raw.items()}

    def score_content(
        self,
        user: dict[str, Any],
        content_id: int,
        base_prefs: dict[int, float],
        personal_tags: dict[int, float],
        group_scores: dict[int, float],
    ) -> dict[str, Any] | None:
        content = self.content.get(content_id)
        ctags = self.content_tags.get(content_id, {})
        if not content or not ctags:
            return None

        tag_match_raw = sum(base_prefs.get(tag_id, 0.0) * weight for tag_id, weight in ctags.items())
        tag_match_score = min(tag_match_raw * 2, 10.0)
        user_behavior_score = 0.0
        personal_hits = [
            personal_tags[tag_id] * weight for tag_id, weight in ctags.items() if tag_id in personal_tags
        ]
        if personal_hits:
            user_behavior_score = min(sum(personal_hits) / len(personal_hits), 10.0)
        group_behavior_score = group_scores.get(content_id, 0.0)
        quality_score = safe_float(content.get("rating"))
        random_factor = random.random() * 0.12
        final_score = (
            tag_match_score * 0.5
            + group_behavior_score * 0.2
            + user_behavior_score * 0.2
            + quality_score * 0.1
            + random_factor
        )
        if tag_match_score <= 0 and group_behavior_score <= 0 and user_behavior_score <= 0:
            return None

        matched = []
        for tag_id, weight in sorted(
            ctags.items(), key=lambda item: base_prefs.get(item[0], 0.0) * item[1], reverse=True
        ):
            if base_prefs.get(tag_id, 0) <= 0:
                continue
            tag = self.tags.get(tag_id, {})
            matched.append(
                {
                    "tag_id": tag_id,
                    "name": tag.get("tag_name") or f"Tag {tag_id}",
                    "cn": tag.get("chinese_name") or "",
                    "contribution": round(base_prefs.get(tag_id, 0.0) * weight, 3),
                }
            )

        type_name = next(
            (t["type_name"] for t in self.content_types if t["type_id"] == content["type_id"]),
            "Content",
        )
        source = self.data_sources.get(content.get("source_id"), {})
        matched_names = [tag["name"] for tag in matched[:3]]
        reason = ", ".join(matched_names) if matched_names else "behavior history and content quality"
        rating_label = (
            "Excellent"
            if quality_score >= 9
            else "Highly rated"
            if quality_score >= 8
            else "Worth watching"
            if quality_score >= 7
            else "Niche pick"
            if quality_score > 0
            else "Unrated"
        )
        return {
            "content_id": content_id,
            "title": display_text(content["title"], f"{type_name} #{content_id}"),
            "original_title": display_text(content["original_title"]),
            "type_id": content["type_id"],
            "type_name": type_name,
            "rating": round(quality_score, 1),
            "release_date": content["release_date"],
            "source_name": source.get("source_name") or "Unknown",
            "popularity": round(safe_float(content.get("popularity")), 2),
            "description": excerpt(display_text(content["description"])),
            "final_score": round(final_score, 4),
            "tag_match_score": round(tag_match_score, 4),
            "group_behavior_score": round(group_behavior_score, 4),
            "user_behavior_score": round(user_behavior_score, 4),
            "quality_score": round(quality_score, 4),
            "matched_tags": matched[:5],
            "rating_label": rating_label,
            "reason": f"Recommended because it matches {reason}, then combines rating, similar-user behavior, and your personal history.",
        }

    def recommend(
        self,
        user_id: int,
        type_id: int | None,
        page_size: int,
        refresh: bool,
    ) -> dict[str, Any]:
        user = self.user_by_id(user_id) or self.users[0]
        key = (user["user_id"], type_id)
        base_prefs = self.base_preferences(user)
        personal_tags = self.personal_tag_scores(user["user_id"])
        group_scores = self.group_content_scores(user)

        if not refresh or key not in self.sessions:
            candidates = [
                content_id
                for content_id, content in self.content.items()
                if type_id is None or content["type_id"] == type_id
            ]
            self.sessions[key] = {"refresh_no": 0, "shown": set(), "candidates": candidates}
        else:
            self.sessions[key]["refresh_no"] += 1

        session = self.sessions[key]
        scored = []
        for content_id in session["candidates"]:
            if content_id in session["shown"]:
                continue
            item = self.score_content(user, content_id, base_prefs, personal_tags, group_scores)
            if item:
                scored.append(item)

        if len(scored) < page_size and session["shown"]:
            session["shown"] = set()
            scored = [
                item
                for content_id in session["candidates"]
                if (item := self.score_content(user, content_id, base_prefs, personal_tags, group_scores))
            ]

        scored.sort(key=lambda item: (-item["final_score"], item["content_id"]))
        if type_id is None:
            picks = []
            used_ids = set()
            for content_type in self.content_types:
                type_pick = next(
                    (
                        item
                        for item in scored
                        if item["type_id"] == content_type["type_id"]
                        and item["content_id"] not in used_ids
                    ),
                    None,
                )
                if type_pick:
                    picks.append(type_pick)
                    used_ids.add(type_pick["content_id"])
                if len(picks) >= page_size:
                    break
            for item in scored:
                if len(picks) >= page_size:
                    break
                if item["content_id"] not in used_ids:
                    picks.append(item)
                    used_ids.add(item["content_id"])
        else:
            picks = scored[:page_size]
        for item in picks:
            session["shown"].add(item["content_id"])
        for index, item in enumerate(picks, start=1):
            item["rank_no"] = index

        return {
            "session": {
                "user_id": user["user_id"],
                "refresh_no": session["refresh_no"],
                "candidate_pool_size": len(session["candidates"]),
                "remaining": max(len(session["candidates"]) - len(session["shown"]), 0),
            },
            "user": self.enrich_user(user),
            "items": picks,
            "interest_distribution": self.interest_distribution(user["user_id"]),
        }

    def log_behavior(self, user_id: int, content_id: int, behavior_type: str, duration: int | None) -> dict[str, Any]:
        if behavior_type not in {"view", "like", "favorite"}:
            raise ValueError("behavior_type must be view, like, or favorite")
        if not self.user_by_id(user_id):
            raise ValueError("unknown user_id")
        if content_id not in self.content:
            raise ValueError("unknown content_id")
        behavior = {
            "behavior_id": len(self.behaviors) + 1,
            "user_id": user_id,
            "content_id": content_id,
            "behavior_type": behavior_type,
            "duration": duration,
        }
        self.behaviors.append(behavior)
        self.sessions.clear()
        return behavior

    def catalog(
        self,
        q: str,
        type_id: int | None,
        limit: int,
        tag_id: int | None = None,
        source_id: int | None = None,
        offset: int = 0,
        sort_by: str = "rating",
    ) -> dict[str, Any]:
        needle = q.strip().lower()
        rows = []
        for content in self.content.values():
            if type_id is not None and content["type_id"] != type_id:
                continue
            if source_id is not None and content.get("source_id") != source_id:
                continue
            if tag_id is not None and tag_id not in self.content_tags.get(content["content_id"], {}):
                continue
            haystack = f"{content['title']} {content['original_title']} {content['description']}".lower()
            if needle and needle not in haystack:
                continue
            type_name = next(
                (t["type_name"] for t in self.content_types if t["type_id"] == content["type_id"]),
                "Content",
            )
            rows.append(
                {
                    "content_id": content["content_id"],
                    "title": display_text(content["title"], f"{type_name} #{content['content_id']}"),
                    "description": excerpt(display_text(content.get("description"))),
                    "type_name": type_name,
                    "rating": round(safe_float(content["rating"]), 1),
                    "popularity": round(safe_float(content.get("popularity")), 2),
                    "release_date": content["release_date"],
                    "source_name": self.data_sources.get(content.get("source_id"), {}).get("source_name", "Unknown"),
                    "tags": self.tags_for_content(content["content_id"]),
                }
            )
        if sort_by == "date":
            rows.sort(key=lambda item: (item["release_date"] or "", item["rating"]), reverse=True)
        elif sort_by == "popularity":
            rows.sort(key=lambda item: (item["popularity"], item["rating"], item["title"]), reverse=True)
        else:
            rows.sort(key=lambda item: (-item["rating"], item["title"]))
        total = len(rows)
        safe_offset = offset if offset < total else 0
        return {
            "items": rows[safe_offset : safe_offset + limit],
            "total": total,
            "offset": safe_offset,
            "limit": limit,
        }


STORE = DataStore.from_sql(SQL_PATH)


class ReusableThreadingHTTPServer(ThreadingHTTPServer):
    allow_reuse_address = True


class AppHandler(BaseHTTPRequestHandler):
    server_version = "PersonalityRecommender/1.0"

    def do_GET(self) -> None:
        parsed = urlparse(self.path)
        if parsed.path == "/":
            self.send_file(WEB_ROOT / "index.html", "text/html; charset=utf-8")
            return
        if parsed.path.startswith("/static/"):
            file_path = WEB_ROOT / parsed.path.removeprefix("/")
            content_type = "text/plain"
            if file_path.suffix == ".css":
                content_type = "text/css; charset=utf-8"
            elif file_path.suffix == ".js":
                content_type = "application/javascript; charset=utf-8"
            elif file_path.suffix == ".svg":
                content_type = "image/svg+xml; charset=utf-8"
            elif file_path.suffix == ".png":
                content_type = "image/png"
            elif file_path.suffix in {".jpg", ".jpeg"}:
                content_type = "image/jpeg"
            elif file_path.suffix == ".webp":
                content_type = "image/webp"
            self.send_file(file_path, content_type)
            return
        if parsed.path == "/api/bootstrap":
            self.send_json(
                {
                    "users": [STORE.enrich_user(user) for user in STORE.users],
                    "mbti": list(STORE.mbti.values()),
                    "zodiac": list(STORE.zodiac.values()),
                    "tags": STORE.public_tags(),
                    "content_types": [{"type_id": None, "type_name": "All"}] + STORE.content_types,
                    "data_sources": sorted(STORE.data_sources.values(), key=lambda item: item["source_name"]),
                    "stats": STORE.stats(),
                }
            )
            return
        if parsed.path == "/api/recommend":
            params = parse_qs(parsed.query)
            user_id = int(params.get("user_id", ["1"])[0])
            raw_type = params.get("type_id", [""])[0]
            type_id = int(raw_type) if raw_type else None
            page_size = min(max(int(params.get("page_size", ["5"])[0]), 1), 20)
            refresh = params.get("refresh", ["0"])[0] in {"1", "true", "yes"}
            self.send_json(STORE.recommend(user_id, type_id, page_size, refresh))
            return
        if parsed.path == "/api/catalog":
            params = parse_qs(parsed.query)
            q = params.get("q", [""])[0]
            raw_type = params.get("type_id", [""])[0]
            type_id = int(raw_type) if raw_type else None
            raw_tag = params.get("tag_id", [""])[0]
            tag_id = int(raw_tag) if raw_tag else None
            raw_source = params.get("source_id", [""])[0]
            source_id = int(raw_source) if raw_source else None
            limit = min(max(int(params.get("limit", ["60"])[0]), 1), 200)
            offset = max(int(params.get("offset", ["0"])[0]), 0)
            sort_by = params.get("sort", ["rating"])[0]
            self.send_json(STORE.catalog(q, type_id, limit, tag_id, source_id, offset, sort_by))
            return
        if parsed.path == "/api/interest":
            params = parse_qs(parsed.query)
            user_id = int(params.get("user_id", ["1"])[0])
            self.send_json(STORE.interest_distribution(user_id))
            return
        self.send_error(404)

    def do_POST(self) -> None:
        parsed = urlparse(self.path)
        if parsed.path == "/api/login":
            try:
                body = self.read_json_body()
                user = STORE.login(str(body.get("login", "")), str(body.get("password", "")))
                self.send_json({"ok": True, "user": user})
            except Exception as exc:
                self.send_json({"ok": False, "error": str(exc)}, status=400)
            return

        if parsed.path == "/api/register":
            try:
                body = self.read_json_body()
                user = STORE.register(
                    str(body.get("username", "")),
                    str(body.get("email", "")),
                    str(body.get("password", "")),
                    int(body.get("mbti_id") or 0),
                    int(body.get("zodiac_id") or 0),
                )
                self.send_json({"ok": True, "user": user})
            except Exception as exc:
                self.send_json({"ok": False, "error": str(exc)}, status=400)
            return

        if parsed.path == "/api/profile":
            try:
                body = self.read_json_body()
                user = STORE.update_user_profile(
                    int(body.get("user_id") or 0),
                    int(body.get("mbti_id") or 0),
                    int(body.get("zodiac_id") or 0),
                )
                self.send_json({"ok": True, "user": user})
            except Exception as exc:
                self.send_json({"ok": False, "error": str(exc)}, status=400)
            return

        if parsed.path != "/api/behavior":
            self.send_error(404)
            return
        try:
            body = self.read_json_body()
            behavior = STORE.log_behavior(
                int(body["user_id"]),
                int(body["content_id"]),
                str(body["behavior_type"]),
                int(body["duration"]) if body.get("duration") not in (None, "") else None,
            )
            self.send_json(
                {
                    "ok": True,
                    "behavior": behavior,
                    "user": STORE.enrich_user(STORE.user_by_id(behavior["user_id"])),
                    "stats": STORE.stats(),
                    "interest_distribution": STORE.interest_distribution(behavior["user_id"]),
                }
            )
        except Exception as exc:
            self.send_json({"ok": False, "error": str(exc)}, status=400)

    def read_json_body(self) -> dict[str, Any]:
        length = int(self.headers.get("Content-Length", "0"))
        raw = self.rfile.read(length).decode("utf-8")
        return json.loads(raw or "{}")

    def send_json(self, payload: dict[str, Any], status: int = 200) -> None:
        encoded = json.dumps(payload, ensure_ascii=False).encode("utf-8")
        self.send_response(status)
        self.send_header("Content-Type", "application/json; charset=utf-8")
        self.send_header("Content-Length", str(len(encoded)))
        self.end_headers()
        self.wfile.write(encoded)

    def send_file(self, path: Path, content_type: str) -> None:
        if not path.exists() or not path.is_file():
            self.send_error(404)
            return
        content = path.read_bytes()
        self.send_response(200)
        self.send_header("Content-Type", content_type)
        self.send_header("Content-Length", str(len(content)))
        self.end_headers()
        self.wfile.write(content)


def main() -> None:
    host = os.environ.get("HOST", "0.0.0.0")
    port = int(os.environ.get("PORT", "8000"))
    server = ReusableThreadingHTTPServer((host, port), AppHandler)
    print(f"Personality Entertainment Recommender running at http://{host}:{port}")
    print(f"Loaded {STORE.stats()['content']} content rows from {SQL_PATH.name}")
    server.serve_forever()


if __name__ == "__main__":
    main()
