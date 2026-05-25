const state = {
  users: [],
  mbti: [],
  zodiac: [],
  tags: [],
  sources: [],
  contentTypes: [],
  stats: {},
  selectedType: "",
  selectedUser: "",
  currentUser: null,
  favoriteTags: [],
  ratings: {},
  favorites: [],
  history: [],
  latestPayload: null,
  latestItems: [],
  catalogItems: [],
  interestDistribution: null,
  catalogOffset: 0,
  catalogTotal: 0,
  catalogPageSize: 12,
  heroItem: null,
  heroIndex: 0,
  detailItem: null,
  activeInterestTag: "",
  needsProfileSetup: false,
};

const $ = (selector) => document.querySelector(selector);
const $$ = (selector) => [...document.querySelectorAll(selector)];

const posterByType = {
  Movie: ["/static/assets/poster_movie_ai.png"],
  Anime: ["/static/assets/poster_anime_ai.png"],
  Game: ["/static/assets/poster_game_ai.png"],
};

const colors = ["#6e63ff", "#37d6c2", "#ff7d6e", "#ffd15d", "#cf5dff", "#5e80ff"];
const hanPattern = /[\u3400-\u9fff]+/g;

const mbtiMeta = {
  INTJ: ["Architect", "Architect", ["Strategic", "Mystery", "Deep Focus", "Sci-Fi"], ["Sci-Fi", "Mystery", "Strategy", "Psychological"], [92, 44, 88, 64, 76]],
  INTP: ["Logician", "Logician", ["Theory", "Speculative", "Deduction", "Philosophy"], ["Sci-Fi", "Mystery", "Puzzle", "Philosophy"], [86, 58, 92, 48, 70]],
  ENTJ: ["Commander", "Commander", ["Ambition", "War", "Power Play", "Epic"], ["Action", "War", "Strategy", "Epic"], [68, 88, 82, 54, 76]],
  ENTP: ["Debater", "Debater", ["Creative", "Twists", "Comedy", "Adventure"], ["Comedy", "Adventure", "Sci-Fi", "Mystery"], [74, 84, 78, 62, 88]],
  INFJ: ["Advocate", "Advocate", ["Idealistic", "Insightful", "Empathetic", "Meaning-Seeking"], ["Sci-Fi", "Mystery", "Healing", "Drama"], [78, 22, 92, 86, 76]],
  INFP: ["Mediator", "Mediator", ["Healing", "Romance", "Music", "Fantasy"], ["Healing", "Romance", "Music", "Fantasy"], [64, 35, 82, 92, 74]],
  ENFJ: ["Protagonist", "Protagonist", ["Growth", "Ensemble", "Warmth", "Inspiring"], ["Drama", "Healing", "Adventure", "Romance"], [68, 82, 76, 88, 80]],
  ENFP: ["Campaigner", "Campaigner", ["Adventure", "Comedy", "High Energy", "Fantasy"], ["Adventure", "Comedy", "Action", "Fantasy"], [72, 94, 70, 84, 88]],
  ISTJ: ["Logistician", "Logistician", ["History", "Order", "Realism", "Crime"], ["History", "Crime", "Documentary", "Strategy"], [82, 48, 74, 52, 58]],
  ISFJ: ["Defender", "Defender", ["Family", "Healing", "Classic", "Slice of Life"], ["Healing", "Slice of Life", "Family", "Classic"], [72, 42, 76, 86, 64]],
  ESTJ: ["Executive", "Executive", ["Action", "Management", "Competition", "Victory"], ["Action", "Sports", "Strategy", "War"], [64, 86, 70, 50, 72]],
  ESFJ: ["Consul", "Consul", ["Social", "Warmth", "Comedy", "Family"], ["Comedy", "Romance", "Family", "Healing"], [58, 82, 64, 88, 76]],
  ISTP: ["Virtuoso", "Virtuoso", ["Action", "Mechanics", "Survival", "Open World"], ["Action", "Open World", "Survival", "Racing"], [70, 76, 78, 42, 88]],
  ISFP: ["Adventurer", "Adventurer", ["Art", "Nature", "Music", "Healing"], ["Artistic", "Music", "Healing", "Adventure"], [62, 66, 70, 88, 86]],
  ESTP: ["Entrepreneur", "Entrepreneur", ["Action", "Speed", "Competition", "Intensity"], ["Action", "Adventure", "Sports", "RPG"], [56, 96, 62, 48, 92]],
  ESFP: ["Entertainer", "Entertainer", ["Lively", "Music", "Comedy", "Romance"], ["Comedy", "Music", "Romance", "Adventure"], [52, 92, 60, 86, 84]],
};

const zodiacMeta = {
  Aries: ["Aries", "♈", "03.21 - 04.19", ["Bold", "Action", "Adventure"], ["Action", "Adventure", "Sports"]],
  Taurus: ["Taurus", "♉", "04.20 - 05.20", ["Healing", "Comfort", "Classic"], ["Healing", "Slice of Life", "Classic"]],
  Gemini: ["Gemini", "♊", "05.21 - 06.21", ["Novelty", "Comedy", "Twists"], ["Comedy", "Mystery", "Adventure"]],
  Cancer: ["Cancer", "♋", "06.22 - 07.22", ["Warmth", "Family", "Memory"], ["Family", "Healing", "Romance"]],
  Leo: ["Leo", "♌", "07.23 - 08.22", ["Heroic", "Stage", "High Energy"], ["Action", "Adventure", "Comedy"]],
  Virgo: ["Virgo", "♍", "08.23 - 09.22", ["Deduction", "Detail", "Growth"], ["Mystery", "Drama", "Strategy"]],
  Libra: ["Libra", "♎", "09.23 - 10.23", ["Aesthetic", "Romance", "Relationships"], ["Romance", "Artistic", "Drama"]],
  Scorpio: ["Scorpio", "♏", "10.24 - 11.22", ["Mystery", "Intensity", "Insight", "Suspense"], ["Mystery", "Sci-Fi", "Fantasy", "Drama"]],
  Sagittarius: ["Sagittarius", "♐", "11.23 - 12.21", ["Distance", "Freedom", "Exploration"], ["Adventure", "Open World", "Fantasy"]],
  Capricorn: ["Capricorn", "♑", "12.22 - 01.19", ["Goals", "Epic", "Realism"], ["Strategy", "History", "Drama"]],
  Aquarius: ["Aquarius", "♒", "01.20 - 02.18", ["Future", "Experimental", "Sci-Fi"], ["Sci-Fi", "Cyberpunk", "Mystery"]],
  Pisces: ["Pisces", "♓", "02.19 - 03.20", ["Romance", "Imagination", "Healing"], ["Healing", "Romance", "Music", "Fantasy"]],
};

function xhrRequest(path, options = {}) {
  return new Promise((resolve, reject) => {
    const request = new XMLHttpRequest();
    request.open(options.method || "GET", path, true);
    request.setRequestHeader("Content-Type", "application/json");
    for (const [key, value] of Object.entries(options.headers || {})) request.setRequestHeader(key, value);
    request.onload = () => {
      resolve({
        ok: request.status >= 200 && request.status < 300,
        status: request.status,
        json: async () => JSON.parse(request.responseText || "{}"),
      });
    };
    request.onerror = () => reject(new Error("Network request failed"));
    request.send(options.body || null);
  });
}

async function api(path, options = {}) {
  let response;
  try {
    if (typeof fetch !== "function") throw new Error("Fetch unavailable");
    response = await fetch(path, {
      headers: { "Content-Type": "application/json", ...(options.headers || {}) },
      ...options,
    });
  } catch (error) {
    if (typeof XMLHttpRequest !== "function") throw error;
    response = await xhrRequest(path, options);
  }
  let payload = {};
  try {
    payload = await response.json();
  } catch {
    payload = { error: "The server did not return valid JSON. Please restart the backend." };
  }
  if (!response.ok || payload.ok === false) {
    throw new Error(payload.error || "Request failed");
  }
  return payload;
}

function stableHash(value) {
  return [...String(value || "")].reduce((hash, char) => (hash * 31 + char.charCodeAt(0)) >>> 0, 7);
}

function typePoster(input) {
  const item = typeof input === "object" && input ? input : { type_name: input };
  const variants = posterByType[item.type_name] || ["/static/assets/hero_recomovie_ai.png"];
  const seed = item.content_id || item.title || item.type_name;
  return variants[stableHash(seed) % variants.length];
}

function translateType(typeName) {
  return { Movie: "Movie", Anime: "Anime", Game: "Game", All: "All" }[typeName] || typeName;
}

function cleanUsername(username) {
  return String(username || "StarryDreamer")
    .replace(/^demo_/, "")
    .split("_")
    .map((part) => part.charAt(0).toUpperCase() + part.slice(1))
    .join("");
}

function setSession(text) {
  const node = $("#sessionLabel");
  if (node) node.textContent = text;
}

function setAuthError(text) {
  const message = String(text || "");
  if (/Network request failed|Failed to fetch/i.test(message)) {
    $("#authError").textContent = "";
    return;
  }
  $("#authError").textContent = message;
}

function storageKey(name) {
  return `recomovie_${name}_${state.selectedUser || "guest"}`;
}

function getMbtiMeta(user = state.currentUser) {
  const code = user?.mbti_code || "INFJ";
  const meta = mbtiMeta[code] || mbtiMeta.INFJ;
  return {
    code,
    cn: meta[0],
    en: meta[1],
    keywords: meta[2],
    suitableTags: meta[3],
    radar: meta[4],
  };
}

function getZodiacMeta(user = state.currentUser) {
  const name = user?.zodiac_name || "Scorpio";
  const meta = zodiacMeta[name] || zodiacMeta.Scorpio;
  return {
    name,
    cn: meta[0],
    symbol: meta[1],
    date: meta[2],
    keywords: meta[3],
    preferredTags: meta[4],
  };
}

function itemTags(item) {
  const source = item.matched_tags || item.tags || [];
  return source
    .map((tag) => (typeof tag === "string" ? tag : tag.name || tag.tag_name))
    .filter(Boolean);
}

function tagMatches(item, tagText) {
  const needle = String(tagText || "").toLowerCase();
  return itemTags(item).some((tag) => String(tag).toLowerCase().includes(needle) || needle.includes(String(tag).toLowerCase()));
}

function normalizeTagLabel(label) {
  const raw = String(label || "").trim();
  const fromData = state.tags.find((tag) => tag.tag_name === raw || tag.chinese_name === raw);
  if (fromData?.tag_name) return fromData.tag_name;
  const cleaned = raw.replace(hanPattern, "").replace(/\s+/g, " ").trim();
  return cleaned || "";
}

function normalizeTagList(tags) {
  return [...new Set((tags || []).map(normalizeTagLabel).filter(Boolean))];
}

function englishText(value, fallback = "") {
  const raw = String(value || "").replace(/\s+/g, " ").trim();
  hanPattern.lastIndex = 0;
  if (!hanPattern.test(raw)) return raw || fallback;
  hanPattern.lastIndex = 0;
  const cleaned = raw.replace(hanPattern, "").replace(/\s+/g, " ").trim();
  return cleaned || fallback;
}

function normalizeStoredItem(item) {
  if (!item) return item;
  return {
    ...item,
    title: englishText(item.title, `${translateType(item.type_name || "Content")} #${item.content_id || ""}`.trim()),
    source_name: englishText(item.source_name, "Recomovie"),
    tags: normalizeTagList(item.tags),
  };
}

function loadLocalState() {
  state.favoriteTags = normalizeTagList(JSON.parse(localStorage.getItem(storageKey("favorite_tags")) || "null") || defaultFavoriteTags());
  state.ratings = JSON.parse(localStorage.getItem(storageKey("user_ratings")) || "{}");
  state.favorites = (JSON.parse(localStorage.getItem(storageKey("favorites")) || "[]") || []).map(normalizeStoredItem);
  state.history = (JSON.parse(localStorage.getItem(storageKey("history")) || "[]") || []).map(normalizeStoredItem);
  for (const rating of Object.values(state.ratings)) {
    rating.tags = normalizeTagList(rating.tags || []);
    rating.item = normalizeStoredItem(rating.item);
  }
  saveFavoriteTags();
  saveRatings();
  saveUserCollections();
}

function saveFavoriteTags() {
  localStorage.setItem(storageKey("favorite_tags"), JSON.stringify(state.favoriteTags));
}

function saveRatings() {
  localStorage.setItem(storageKey("user_ratings"), JSON.stringify(state.ratings));
}

function saveUserCollections() {
  localStorage.setItem(storageKey("favorites"), JSON.stringify(state.favorites));
  localStorage.setItem(storageKey("history"), JSON.stringify(state.history));
}

function defaultFavoriteTags() {
  const mbti = getMbtiMeta();
  const zodiac = getZodiacMeta();
  return [...new Set([...mbti.suitableTags, ...zodiac.preferredTags])].slice(0, 6);
}

function toggleAuthMode(mode) {
  const loginMode = mode === "login";
  $("#showLoginBtn").classList.toggle("active", loginMode);
  $("#showRegisterBtn").classList.toggle("active", !loginMode);
  $("#loginForm").classList.toggle("hidden", !loginMode);
  $("#registerForm").classList.toggle("hidden", loginMode);
  setAuthError("");
}

function showAuth(message = "") {
  $("#authScreen").classList.remove("hidden");
  $("#appShell").classList.add("hidden");
  toggleAuthMode("login");
  setAuthError(message);
}

function showApp() {
  $("#authScreen").classList.add("hidden");
  $("#appShell").classList.remove("hidden");
}

function fillSelect(select, rows, valueKey, labelFn) {
  select.innerHTML = "";
  for (const row of rows) {
    const option = document.createElement("option");
    option.value = row[valueKey];
    option.textContent = labelFn(row);
    select.appendChild(option);
  }
}

function populateAuthOptions() {
  return true;
}

function addPlaceholderOption(select, text) {
  const option = document.createElement("option");
  option.value = "";
  option.textContent = text;
  option.disabled = true;
  option.selected = true;
  select.prepend(option);
}

function populateProfileForm(required = false) {
  fillSelect($("#profileMbtiSelect"), state.mbti, "mbti_id", (item) => `${item.mbti_code} - ${mbtiMeta[item.mbti_code]?.[0] || item.description}`);
  fillSelect($("#profileZodiacSelect"), state.zodiac, "zodiac_id", (item) => zodiacMeta[item.zodiac_name]?.[0] || item.zodiac_name);
  if (required) {
    addPlaceholderOption($("#profileMbtiSelect"), "Select your MBTI");
    addPlaceholderOption($("#profileZodiacSelect"), "Select your zodiac sign");
    $("#profileMbtiSelect").value = "";
    $("#profileZodiacSelect").value = "";
  } else {
    $("#profileMbtiSelect").value = state.currentUser?.mbti_id || "";
    $("#profileZodiacSelect").value = state.currentUser?.zodiac_id || "";
  }

  const picker = $("#profileTags");
  picker.innerHTML = "";
  const tagRows = state.tags.length
    ? state.tags.slice(0, 36).map((tag) => tag.tag_name || tag.chinese_name)
    : [...new Set([...Object.values(mbtiMeta).flatMap((item) => item[3]), ...Object.values(zodiacMeta).flatMap((item) => item[4])])];
  for (const label of tagRows) {
    const button = document.createElement("button");
    button.type = "button";
    button.textContent = label;
    button.classList.toggle("active", state.favoriteTags.includes(label));
    button.addEventListener("click", () => {
      if (state.favoriteTags.includes(label)) {
        state.favoriteTags = state.favoriteTags.filter((tag) => tag !== label);
      } else {
        state.favoriteTags = [...state.favoriteTags, label].slice(0, 10);
      }
      button.classList.toggle("active");
    });
    picker.appendChild(button);
  }
}

function renderBootstrap(data) {
  state.users = data.users || [];
  state.mbti = data.mbti || [];
  state.zodiac = data.zodiac || [];
  state.tags = data.tags || [];
  state.sources = data.data_sources || [];
  state.contentTypes = data.content_types || [];
  state.stats = data.stats || {};
  populateAuthOptions();
  renderTypeTabs();
  populateCatalogFilters();
}

function renderTypeTabs() {
  const tabs = $("#typeTabs");
  tabs.innerHTML = "";
  for (const type of state.contentTypes) {
    const button = document.createElement("button");
    button.textContent = translateType(type.type_name);
    button.dataset.typeId = type.type_id ?? "";
    button.className = button.dataset.typeId === state.selectedType ? "active" : "";
    button.addEventListener("click", () => {
      state.selectedType = button.dataset.typeId;
      syncCatalogTypeFilter(state.selectedType);
      [...tabs.children].forEach((child) => child.classList.remove("active"));
      button.classList.add("active");
      loadCatalog({ reset: true });
      loadRecommendations(false);
    });
    tabs.appendChild(button);
  }
  if (!tabs.querySelector(".active")) tabs.firstElementChild?.classList.add("active");
}

function populateCatalogFilters() {
  const tagSelect = $("#catalogTagFilter");
  const typeSelect = $("#catalogTypeFilter");
  if (tagSelect) {
    const selected = tagSelect.value;
    tagSelect.innerHTML = `<option value="">All Tags</option>`;
    for (const tag of state.tags.slice(0, 80)) {
      const option = document.createElement("option");
      option.value = tag.tag_id;
      option.textContent = tag.tag_name || tag.chinese_name || `Tag ${tag.tag_id}`;
      tagSelect.appendChild(option);
    }
    tagSelect.value = selected;
  }
  if (typeSelect) {
    const selected = typeSelect.value || state.selectedType;
    const desiredOrder = ["Movie", "Game", "Anime"];
    const rows = state.contentTypes
      .filter((type) => type.type_id)
      .sort((a, b) => desiredOrder.indexOf(a.type_name) - desiredOrder.indexOf(b.type_name));
    typeSelect.innerHTML = "";
    for (const type of rows) {
      const option = document.createElement("option");
      option.value = type.type_id;
      option.textContent = translateType(type.type_name);
      typeSelect.appendChild(option);
    }
    typeSelect.value = [...typeSelect.options].some((option) => option.value === selected) ? selected : typeSelect.options[0]?.value || "";
  }
}

function syncCatalogTypeFilter(typeId) {
  const typeSelect = $("#catalogTypeFilter");
  if (!typeSelect || !typeId) return;
  if ([...typeSelect.options].some((option) => option.value === String(typeId))) {
    typeSelect.value = String(typeId);
  }
}

function localActivityScore(user = state.currentUser) {
  const backendScore = Number(user?.activity_score || 0);
  const localScore = state.history.length + state.favorites.length * 2 + Object.keys(state.ratings).length * 2;
  return Math.max(backendScore, localScore);
}

function activityLevel(user = state.currentUser) {
  const backendLevel = Number(user?.activity_level || 1);
  const localLevel = Math.floor(localActivityScore(user) / 5) + 1;
  return Math.max(1, Math.min(99, Math.max(backendLevel, localLevel)));
}

function updateProfile(user, stats = {}) {
  if (!user) return;
  const mergedStats = { ...state.stats, ...stats };
  const displayName = cleanUsername(user.username);
  $("#miniUsername").textContent = displayName;
  $("#profileGreeting").textContent = `Hi, ${displayName}`;
  $("#profileSubline").textContent = user.email || "Welcome back. Discover more content you may love.";
  $("#profileMbtiBadge").textContent = user.mbti_code || "MBTI";
  $("#profileZodiacBadge").textContent = getZodiacMeta(user).cn;
  $("#profileType").textContent = user.behavior_count > 0 ? "Returning User" : "Cold Start";
  $("#profileFavorites").textContent = Math.max(state.favorites.length, user.favorite_count ?? 0);
  $("#profileBehaviors").textContent = Math.max(state.history.length, user.behavior_count ?? stats.behaviors ?? 0);
  const level = activityLevel(user);
  $("#miniLevel").textContent = `Lv.${level}`;
  $("#miniLevel").title = `Activity level · ${localActivityScore(user).toFixed(1)} activity points`;
  $("#sideProfileText").textContent = `${user.mbti_code || "MBTI"} x ${getZodiacMeta(user).cn}, generating recommendations from ${mergedStats.content || 0} content items and ${state.favoriteTags.length} interest tags.`;
}

function renderHero(item, index = 0) {
  if (!item) return;
  state.heroItem = item;
  state.heroIndex = index;
  $("#heroTitle").textContent = item.title;
  $("#heroDescription").textContent = item.description || item.reason || "Recommended from your profile signals.";
  $("#heroScore").textContent = Number(item.client_score || item.final_score || item.rating || 0).toFixed(1);
  const pills = $("#heroTagPills");
  pills.innerHTML = "";
  for (const tag of itemTags(item).slice(0, 3)) {
    const node = document.createElement("span");
    node.textContent = tag;
    pills.appendChild(node);
  }
  renderHeroDots();
}

function renderHeroDots() {
  const dots = $("#heroDots");
  const items = state.latestItems.slice(0, 3);
  dots.innerHTML = "";
  items.forEach((item, index) => {
    const button = document.createElement("button");
    button.type = "button";
    button.className = index === state.heroIndex ? "active" : "";
    button.setAttribute("aria-label", `Show top pick ${index + 1}: ${item.title}`);
    if (index === state.heroIndex) button.setAttribute("aria-current", "true");
    const rank = document.createElement("span");
    rank.className = "hero-dot-rank";
    rank.textContent = `Top ${index + 1}`;
    const title = document.createElement("span");
    title.className = "hero-dot-title";
    title.textContent = item.title;
    button.append(rank, title);
    button.addEventListener("click", () => renderHero(item, index));
    dots.appendChild(button);
  });
}

function ratingEffect(item) {
  const rating = state.ratings[item.content_id]?.rating_value;
  if (rating === undefined) return 0;
  if (rating >= 9) return 1.4;
  if (rating >= 8) return 1.0;
  if (rating >= 7) return 0.55;
  if (rating >= 5) return 0.2;
  return -1.5;
}

function interestEffect(item) {
  return state.favoriteTags.reduce((score, tag) => score + (tagMatches(item, tag) ? 0.35 : 0), 0);
}

function applyClientScores(items) {
  const scored = (items || [])
    .map((item) => {
      const base = Number(item.final_score || item.rating || 0);
      const clientScore = Math.max(0, base + ratingEffect(item) + interestEffect(item));
      return { ...item, client_score: clientScore };
    })
    .sort((a, b) => b.client_score - a.client_score);
  const mixed = state.selectedType ? scored : diversifyByType(scored);
  return mixed.map((item, index) => ({ ...item, rank_no: index + 1 }));
}

function diversifyByType(items, limit = items.length) {
  const picked = [];
  const used = new Set();
  for (const typeName of ["Movie", "Anime", "Game"]) {
    const candidate = items.find((item) => item.type_name === typeName && !used.has(item.content_id));
    if (candidate) {
      picked.push(candidate);
      used.add(candidate.content_id);
    }
  }
  for (const item of items) {
    if (picked.length >= limit) break;
    if (!used.has(item.content_id)) {
      picked.push(item);
      used.add(item.content_id);
    }
  }
  return picked.slice(0, limit);
}

function metric(label, value) {
  const node = document.createElement("div");
  node.className = "metric";
  node.innerHTML = `<span>${label}</span><strong>${Number(value || 0).toFixed(1)}</strong>`;
  return node;
}

function renderCardGrid(items, grid, compact = false) {
  grid.innerHTML = "";
  if (!items.length) {
    const empty = document.createElement("div");
    empty.className = "empty-state";
    empty.textContent = "No matches yet. Adjust interest tags or switch content type.";
    grid.appendChild(empty);
    return;
  }
  const template = $("#recommendationTemplate");
  for (const item of items) {
    const card = template.content.firstElementChild.cloneNode(true);
    card.querySelector(".poster img").src = typePoster(item);
    card.querySelector(".rating-badge").textContent = item.rating > 0 ? Number(item.rating).toFixed(1) : "N/A";
    card.querySelector(".rank").textContent = `#${item.rank_no || "-"}`;
    card.querySelector(".type-pill").textContent = translateType(item.type_name);
    card.querySelector("h3").textContent = item.title;
    card.querySelector(".meta").innerHTML = [
      `${item.release_date || "Unknown date"}`,
      `${item.source_name || "Unknown"}`,
      `Score ${Number(item.client_score || item.final_score || item.rating || 0).toFixed(1)}`,
    ].join(" · ");
    card.querySelector(".description").textContent = item.description || item.original_title || "No description available";
    card.querySelector(".evaluation").textContent = item.reason
      ? `${item.rating_label || "Match"} · ${item.reason}`
      : `Matches ${itemTags(item).slice(0, 3).join(", ") || "your interest profile"}.`;

    const scoreGrid = card.querySelector(".score-grid");
    if (compact) scoreGrid.remove();
    else {
      scoreGrid.appendChild(metric("Overall", item.client_score || item.final_score));
      scoreGrid.appendChild(metric("Tags", item.tag_match_score));
      scoreGrid.appendChild(metric("Similar", item.group_behavior_score));
      scoreGrid.appendChild(metric("Personal", item.user_behavior_score));
    }

    const tagList = card.querySelector(".tag-list");
    for (const tag of itemTags(item).slice(0, compact ? 3 : 5)) {
      const pill = document.createElement("span");
      pill.textContent = tag;
      tagList.appendChild(pill);
    }

    for (const button of card.querySelectorAll(".actions button")) {
      button.addEventListener("click", () => {
        if (button.dataset.action === "detail") openDetail(item);
        else logBehavior(item, button.dataset.action);
      });
    }
    grid.appendChild(card);
  }
}

function renderRecommendations(payload) {
  state.latestPayload = payload;
  state.interestDistribution = payload.interest_distribution || state.interestDistribution;
  updateProfile(payload.user);
  setSession(`Round ${payload.session.refresh_no + 1} · ${payload.session.candidate_pool_size} candidates · ratings update the ranking in real time`);

  state.latestItems = applyClientScores(payload.items || []);
  renderHero(state.latestItems[0], 0);
  renderCardGrid(state.latestItems.slice(0, 5), $("#recommendationGrid"));
  renderInsights();
  renderInterestTabs();
  renderInterestGrid();
}

async function loadRecommendations(refresh) {
  if (!state.currentUser) return;
  if (state.needsProfileSetup) {
    showToast("Please complete profile setup before refreshing.");
    openProfileModal({ required: true });
    return;
  }
  const params = new URLSearchParams({
    user_id: state.selectedUser,
    page_size: "12",
    refresh: refresh ? "1" : "0",
  });
  if (state.selectedType) params.set("type_id", state.selectedType);
  setSession(refresh ? "Refreshing recommendations..." : "Calculating recommendations from your profile...");
  const payload = await api(`/api/recommend?${params.toString()}`);
  renderRecommendations(payload);
}

async function logBehavior(item, behaviorType) {
  if (!state.currentUser) return;
  const payload = await api("/api/behavior", {
    method: "POST",
    body: JSON.stringify({
      user_id: Number(state.selectedUser),
      content_id: item.content_id,
      behavior_type: behaviorType,
      duration: behaviorType === "view" ? 360 : null,
    }),
  });
  state.interestDistribution = payload.interest_distribution || state.interestDistribution;
  if (payload.user) {
    state.currentUser = payload.user;
    state.users = state.users.map((user) => (user.user_id === payload.user.user_id ? payload.user : user));
    localStorage.setItem("recomovie_user", JSON.stringify(payload.user));
  }
  rememberBehavior(item, behaviorType);
  renderInterestDistribution();
  setSession(`${{ view: "Watch", like: "Like", favorite: "Favorite" }[behaviorType] || behaviorType} saved. Recommendation preferences updated.`);
  await loadRecommendations(true);
}

function snapshotItem(item) {
  return {
    content_id: item.content_id,
    title: item.title,
    type_name: item.type_name,
    rating: item.rating,
    source_name: item.source_name,
    release_date: item.release_date,
    tags: itemTags(item).slice(0, 6),
    updated_at: new Date().toISOString(),
  };
}

function rememberBehavior(item, behaviorType) {
  const snap = { ...snapshotItem(item), behavior_type: behaviorType };
  state.history = [snap, ...state.history.filter((entry) => entry.content_id !== item.content_id)].slice(0, 40);
  if (behaviorType === "favorite") {
    state.favorites = [snap, ...state.favorites.filter((entry) => entry.content_id !== item.content_id)].slice(0, 60);
  }
  saveUserCollections();
  updateProfile(state.currentUser, state.stats);
}

function isFavoriteItem(item) {
  return state.favorites.some((entry) => Number(entry.content_id) === Number(item.content_id));
}

async function loadCatalog(options = {}) {
  if (state.needsProfileSetup) return;
  if (options.reset) state.catalogOffset = 0;
  if (options.advance) {
    const nextOffset = state.catalogOffset + state.catalogPageSize;
    state.catalogOffset = state.catalogTotal && nextOffset >= state.catalogTotal ? 0 : nextOffset;
  }
  const params = new URLSearchParams({
    q: $("#searchInput").value,
    limit: String(state.catalogPageSize),
    offset: String(state.catalogOffset),
    sort: $("#catalogSort")?.value || "rating",
  });
  const catalogType = $("#catalogTypeFilter")?.value || state.selectedType;
  if (catalogType) params.set("type_id", catalogType);
  if ($("#catalogTagFilter")?.value) params.set("tag_id", $("#catalogTagFilter").value);
  const table = $("#catalogTable");
  table.innerHTML = `<div class="catalog-empty">Loading catalog...</div>`;
  const payload = await api(`/api/catalog?${params.toString()}`);
  state.catalogItems = payload.items || [];
  state.catalogTotal = payload.total ?? state.catalogItems.length;
  state.catalogOffset = payload.offset ?? state.catalogOffset;
  renderCatalogTable();
  renderInterestGrid();
}

function sortCatalogItems(items) {
  const mode = $("#catalogSort")?.value || "rating";
  const sorted = [...items];
  if (mode === "date") {
    sorted.sort((a, b) => String(b.release_date || "").localeCompare(String(a.release_date || "")) || Number(b.rating || 0) - Number(a.rating || 0));
  } else if (mode === "popularity") {
    sorted.sort((a, b) => Number(b.popularity || 0) - Number(a.popularity || 0) || Number(b.rating || 0) - Number(a.rating || 0));
  } else {
    sorted.sort((a, b) => Number(b.rating || 0) - Number(a.rating || 0) || String(a.title || "").localeCompare(String(b.title || "")));
  }
  return sorted;
}

function renderCatalogTable() {
  const table = $("#catalogTable");
  table.innerHTML = "";
  const total = state.catalogTotal || state.catalogItems.length;
  const start = state.catalogItems.length ? state.catalogOffset + 1 : 0;
  const end = state.catalogOffset + state.catalogItems.length;
  $("#catalogCount").textContent = total > state.catalogItems.length ? `${start}-${end} of ${total}` : `${state.catalogItems.length} items`;
  if (!state.catalogItems.length) {
    table.innerHTML = `<div class="catalog-empty">No catalog items found. Try another search or category.</div>`;
    return;
  }
  for (const item of state.catalogItems) {
    const row = document.createElement("div");
    row.className = "catalog-row";
    const tags = itemTags(item).slice(0, 3);
    const favored = isFavoriteItem(item);
    row.innerHTML = `
      <img src="${typePoster(item)}" alt="" />
      <div class="catalog-main">
        <strong>${escapeHtml(item.title)}</strong>
        <span>${translateType(item.type_name)} · ${item.release_date || "Unknown date"} · ${escapeHtml(item.source_name || "")}</span>
        <p>${escapeHtml(item.description || "No description available")}</p>
        <div class="catalog-tags">${tags.map((tag) => `<i>${escapeHtml(tag)}</i>`).join("")}</div>
      </div>
      <div class="catalog-side">
        <em>${Number(item.rating).toFixed(1)}</em>
        <button type="button" data-catalog-action="detail">Rate</button>
        <button type="button" data-catalog-action="favorite" class="${favored ? "active" : ""}">${favored ? "Favorited" : "Favorite"}</button>
      </div>
    `;
    row.addEventListener("click", () => openDetail(item));
    for (const button of row.querySelectorAll("[data-catalog-action]")) {
      button.addEventListener("click", async (event) => {
        event.stopPropagation();
        const action = button.dataset.catalogAction;
        if (action === "detail") {
          openDetail(item);
          return;
        }
        button.disabled = true;
        try {
          await logBehavior(item, "favorite");
          renderCatalogTable();
        } catch (error) {
          showToast(error.message);
          button.disabled = false;
        }
      });
    }
    table.appendChild(row);
  }
}

function renderInterestTabs() {
  const tabs = $("#interestTagTabs");
  tabs.innerHTML = "";
  const tags = state.favoriteTags.length ? state.favoriteTags : defaultFavoriteTags();
  if (!state.activeInterestTag || !tags.includes(state.activeInterestTag)) state.activeInterestTag = tags[0] || "";
  for (const tag of tags.slice(0, 6)) {
    const button = document.createElement("button");
    button.textContent = tag;
    button.classList.toggle("active", tag === state.activeInterestTag);
    button.addEventListener("click", () => {
      state.activeInterestTag = tag;
      renderInterestTabs();
      renderInterestGrid();
    });
    tabs.appendChild(button);
  }
}

function renderInterestGrid() {
  const source = [...state.latestItems, ...state.catalogItems.map((item) => ({ ...item, client_score: item.rating }))];
  const seen = new Set();
  const filtered = source
    .filter((item) => !state.activeInterestTag || tagMatches(item, state.activeInterestTag))
    .filter((item) => {
      if (seen.has(item.content_id)) return false;
      seen.add(item.content_id);
      return true;
    })
    .sort((a, b) => Number(b.client_score || b.rating || 0) - Number(a.client_score || a.rating || 0));
  const fallbackMixed = source
    .filter((item) => !seen.has(item.content_id))
    .sort((a, b) => Number(b.client_score || b.rating || 0) - Number(a.client_score || a.rating || 0));
  const mixed = diversifyByType([...filtered, ...fallbackMixed], 5)
    .map((item, index) => ({ ...item, rank_no: index + 1 }));
  renderCardGrid(mixed, $("#interestGrid"), true);
}

function renderInsights() {
  renderMbtiPanel();
  renderZodiacPanel();
  renderInterestDistribution();
}

function renderMbtiPanel() {
  const meta = getMbtiMeta();
  $("#mbtiCode").textContent = meta.code;
  $("#mbtiName").textContent = `${meta.cn} Personality`;
  $("#mbtiDescription").textContent = `${meta.code} is more likely to enjoy ${meta.suitableTags.slice(0, 3).join(", ")}. Recommendation reasons combine these preferences with zodiac tags, ratings, and behavior history.`;
  $("#mbtiKeywords").innerHTML = meta.keywords.map((item) => `<span>${item}</span>`).join("");
  $("#mbtiTypes").innerHTML = meta.suitableTags.slice(0, 4).map((tag) => `<span>${tag}</span>`).join("");
  const posters = state.latestItems
    .filter((item) => meta.suitableTags.some((tag) => tagMatches(item, tag)))
    .slice(0, 4);
  const fallback = posters.length ? posters : state.latestItems.slice(0, 4);
  $("#mbtiMatchCount").textContent = `${fallback.length} items`;
  $("#mbtiSimilar").innerHTML = fallback
    .map((item) => `
      <button type="button" data-mbti-match="${item.content_id}" title="${escapeHtml(item.title)}">
        <img src="${typePoster(item)}" alt="" />
        <span>${escapeHtml(item.title)}</span>
      </button>
    `)
    .join("");
  for (const button of $$("#mbtiSimilar [data-mbti-match]")) {
    button.addEventListener("click", () => {
      const item = hydrateItem({ content_id: Number(button.dataset.mbtiMatch) });
      if (item) openDetail(item);
    });
  }
  drawRadar(meta.radar);
}

function drawRadar(values) {
  const canvas = $("#mbtiRadar");
  const ctx = canvas.getContext("2d");
  const w = canvas.width;
  const h = canvas.height;
  const cx = w / 2;
  const cy = h / 2 - 2;
  const radius = 62;
  const labels = [
    ["Introversion", "I"],
    ["Intuition", "N"],
    ["Feeling", "F"],
    ["Judging", "J"],
    ["Energy", "E"],
  ];
  ctx.clearRect(0, 0, w, h);
  ctx.save();
  ctx.strokeStyle = "rgba(170, 190, 230, 0.18)";
  ctx.lineWidth = 1;
  for (let level = 1; level <= 4; level++) {
    drawPolygon(ctx, labels.length, cx, cy, (radius * level) / 4);
  }
  labels.forEach((label, index) => {
    const angle = -Math.PI / 2 + (index * Math.PI * 2) / labels.length;
    ctx.beginPath();
    ctx.moveTo(cx, cy);
    ctx.lineTo(cx + Math.cos(angle) * radius, cy + Math.sin(angle) * radius);
    ctx.stroke();
  });
  ctx.beginPath();
  values.forEach((value, index) => {
    const angle = -Math.PI / 2 + (index * Math.PI * 2) / values.length;
    const r = radius * (value / 100);
    const x = cx + Math.cos(angle) * r;
    const y = cy + Math.sin(angle) * r;
    if (index === 0) ctx.moveTo(x, y);
    else ctx.lineTo(x, y);
  });
  ctx.closePath();
  ctx.fillStyle = "rgba(110, 99, 255, 0.54)";
  ctx.strokeStyle = "#a68dff";
  ctx.lineWidth = 2;
  ctx.fill();
  ctx.stroke();
  values.forEach((value, index) => {
    const angle = -Math.PI / 2 + (index * Math.PI * 2) / labels.length;
    const x = cx + Math.cos(angle) * radius * (value / 100);
    const y = cy + Math.sin(angle) * radius * (value / 100);
    ctx.beginPath();
    ctx.arc(x, y, 3.5, 0, Math.PI * 2);
    ctx.fillStyle = "#37d6c2";
    ctx.fill();
    ctx.strokeStyle = "rgba(255,255,255,.85)";
    ctx.stroke();
  });
  labels.forEach(([name, short], index) => {
    const angle = -Math.PI / 2 + (index * Math.PI * 2) / labels.length;
    const x = cx + Math.cos(angle) * (radius + 30);
    const y = cy + Math.sin(angle) * (radius + 28);
    const align = x < cx - 10 ? "right" : x > cx + 10 ? "left" : "center";
    ctx.textAlign = "center";
    ctx.textAlign = align;
    ctx.fillStyle = "#f2f5ff";
    ctx.font = "700 10px sans-serif";
    ctx.fillText(short, x, y - 4);
    ctx.fillStyle = "#9faac2";
    ctx.font = "9px sans-serif";
    ctx.fillText(`${values[index]}%`, x, y + 9);
    ctx.fillStyle = "#cbd4ea";
    ctx.font = "9px sans-serif";
    ctx.fillText(name, x, y + 22);
  });
  ctx.textAlign = "start";
  ctx.restore();
}

function drawPolygon(ctx, points, cx, cy, radius) {
  ctx.beginPath();
  for (let index = 0; index < points; index++) {
    const angle = -Math.PI / 2 + (index * Math.PI * 2) / points;
    const x = cx + Math.cos(angle) * radius;
    const y = cy + Math.sin(angle) * radius;
    if (index === 0) ctx.moveTo(x, y);
    else ctx.lineTo(x, y);
  }
  ctx.closePath();
  ctx.stroke();
}

function renderZodiacPanel() {
  const meta = getZodiacMeta();
  $("#zodiacTitle").textContent = `Your Zodiac: ${meta.cn}`;
  $("#zodiacDate").textContent = meta.date;
  $("#zodiacSymbol").textContent = meta.symbol;
  $("#zodiacKeywords").innerHTML = meta.keywords.map((tag) => `<span>${tag}</span>`).join("");
  $("#zodiacDescription").textContent = `${meta.cn} connects with your content profile, so Recomovie raises the weight of ${meta.preferredTags.join(", ")}.`;
  const rows = meta.preferredTags.map((tag, index) => ({
    label: tag,
    value: Math.max(58, 95 - index * 9 + (state.favoriteTags.includes(tag) ? 5 : 0)),
  }));
  $("#zodiacVisual").innerHTML = `
    <div class="zodiac-visual-title">Zodiac Content Fit</div>
    ${rows
      .map((row, index) => `
      <div class="zodiac-match" style="--value:${row.value}; --delay:${index}">
        <span>${row.label}</span>
        <strong>${row.value}%</strong>
      </div>
    `)
      .join("")}
  `;
  $("#zodiacBars").innerHTML = rows
    .map((row) => `<div class="preference-row"><span>${row.label}</span><div class="bar-track"><span style="width:${row.value}%"></span></div><strong>${row.value}%</strong></div>`)
    .join("");
}

function distributionRows() {
  if (state.interestDistribution?.rows?.length) {
    return state.interestDistribution.rows
      .filter((row) => Number(row.percent) > 0)
      .map((row) => ({
        label: row.label,
        value: Number(row.value || row.percent || 1),
        percent: Number(row.percent || 0),
      }));
  }
  const weights = {};
  for (const tag of state.favoriteTags) weights[tag] = (weights[tag] || 0) + 2;
  for (const rating of Object.values(state.ratings)) {
    const value = Number(rating.rating_value);
    const delta = value >= 9 ? 5 : value >= 8 ? 4 : value >= 7 ? 2 : value >= 5 ? 1 : -2;
    for (const tag of rating.tags || []) weights[tag] = (weights[tag] || 0) + delta;
  }
  const positive = Object.entries(weights)
    .map(([label, value]) => ({ label, value: Math.max(0.5, value) }))
    .sort((a, b) => b.value - a.value);
  const top = positive.slice(0, 5);
  const other = positive.slice(5).reduce((sum, row) => sum + row.value, 0);
  if (other > 0) top.push({ label: "Other", value: other });
  const total = top.reduce((sum, row) => sum + row.value, 0) || 1;
  return top.map((row) => ({ ...row, percent: Math.round((row.value / total) * 100) }));
}

function renderInterestDistribution() {
  const rows = distributionRows();
  let current = 0;
  const segments = rows.map((row, index) => {
    const start = current;
    current += row.percent * 3.6;
    return `${colors[index % colors.length]} ${start}deg ${current}deg`;
  });
  $("#interestDonut").style.background = `conic-gradient(${segments.join(", ")})`;
  $("#interestLegend").innerHTML = rows
    .map((row, index) => `<div class="legend-row"><span class="legend-dot" style="background:${colors[index % colors.length]}"></span><span>${row.label}</span><strong>${row.percent}%</strong></div>`)
    .join("");
  const behaviorCount = state.interestDistribution?.behavior_count ?? 0;
  $("#ratingSummary").textContent = behaviorCount ? `${behaviorCount} signals` : "Profile baseline";
}

function openProfileModal(options = {}) {
  const required = options?.required === true;
  state.needsProfileSetup = required;
  populateProfileForm(required);
  $("#profileModal").classList.toggle("required-setup", required);
  $("#profileModal").classList.remove("hidden");
}

async function saveProfile() {
  if (!$("#profileMbtiSelect").value || !$("#profileZodiacSelect").value) {
    showToast("Please select your MBTI and zodiac sign first.");
    return;
  }
  const payload = await api("/api/profile", {
    method: "POST",
    body: JSON.stringify({
      user_id: Number(state.selectedUser),
      mbti_id: Number($("#profileMbtiSelect").value),
      zodiac_id: Number($("#profileZodiacSelect").value),
    }),
  });
  state.currentUser = payload.user;
  state.users = state.users.map((user) => (user.user_id === payload.user.user_id ? payload.user : user));
  localStorage.setItem("recomovie_user", JSON.stringify(payload.user));
  if (state.needsProfileSetup || !state.favoriteTags.length) state.favoriteTags = defaultFavoriteTags();
  saveFavoriteTags();
  $("#profileModal").classList.add("hidden");
  state.needsProfileSetup = false;
  const saveButton = $("#saveProfileBtn");
  const originalText = saveButton.textContent;
  saveButton.disabled = true;
  saveButton.textContent = "Generating...";
  const launch = showRecommendationLaunch(payload.user);
  try {
    await Promise.all([
      launch,
      (async () => {
        await loadRecommendations(false);
        await loadCatalog({ reset: true });
      })(),
    ]);
  } finally {
    hideRecommendationLaunch();
    saveButton.disabled = false;
    saveButton.textContent = originalText;
  }
}

function openDetail(item) {
  state.detailItem = item;
  $("#detailPoster").src = typePoster(item);
  $("#detailType").textContent = translateType(item.type_name);
  $("#detailTitle").textContent = item.title;
  $("#detailMeta").textContent = `${item.release_date || "Unknown date"} · ${item.source_name || "Unknown"} · Site rating ${Number(item.rating || 0).toFixed(1)}`;
  $("#detailReason").textContent = item.reason || `Recommended because it matches ${itemTags(item).slice(0, 4).join(", ") || "your interest profile"}, then reranks with your rating feedback.`;
  const scores = $("#detailScores");
  scores.innerHTML = "";
  scores.appendChild(metric("Overall", item.client_score || item.final_score || item.rating));
  scores.appendChild(metric("Tags", item.tag_match_score || interestEffect(item) * 10));
  scores.appendChild(metric("Quality", item.rating));
  scores.appendChild(metric("Feedback", ratingEffect(item)));
  const rating = state.ratings[item.content_id]?.rating_value;
  $("#ratingSlider").value = rating ?? 8;
  $("#ratingValue").textContent = rating === undefined ? "None" : `${Number(rating).toFixed(1)} / 10`;
  updateDetailFavoriteButton();
  $("#detailModal").classList.remove("hidden");
}

function updateDetailFavoriteButton() {
  const button = $("#favoriteDetailBtn");
  const favored = state.detailItem ? isFavoriteItem(state.detailItem) : false;
  button.classList.toggle("active", favored);
  button.textContent = favored ? "Favorited" : "Favorite";
}

async function favoriteCurrentDetail() {
  if (!state.detailItem) return;
  const button = $("#favoriteDetailBtn");
  button.disabled = true;
  try {
    await logBehavior(state.detailItem, "favorite");
    updateDetailFavoriteButton();
    if (state.catalogItems.length) renderCatalogTable();
  } catch (error) {
    showToast(error.message);
  } finally {
    button.disabled = false;
  }
}

async function saveCurrentRating() {
  if (!state.detailItem) return;
  const value = Number($("#ratingSlider").value);
  state.ratings[state.detailItem.content_id] = {
    rating_id: `${state.selectedUser}-${state.detailItem.content_id}`,
    user_id: Number(state.selectedUser),
    content_id: state.detailItem.content_id,
    rating_value: value,
    tags: itemTags(state.detailItem).slice(0, 6),
    item: {
      content_id: state.detailItem.content_id,
      title: state.detailItem.title,
      type_name: state.detailItem.type_name,
      rating: state.detailItem.rating,
    },
    updated_at: new Date().toISOString(),
  };
  saveRatings();
  const payload = await api("/api/behavior", {
    method: "POST",
    body: JSON.stringify({
      user_id: Number(state.selectedUser),
      content_id: state.detailItem.content_id,
      behavior_type: value >= 8 ? "like" : "view",
      duration: null,
    }),
  });
  state.interestDistribution = payload.interest_distribution || state.interestDistribution;
  if (payload.user) {
    state.currentUser = payload.user;
    state.users = state.users.map((user) => (user.user_id === payload.user.user_id ? payload.user : user));
    localStorage.setItem("recomovie_user", JSON.stringify(payload.user));
  }
  $("#ratingValue").textContent = `${value.toFixed(1)} / 10`;
  showToast(`Saved ${value.toFixed(1)} rating for ${state.detailItem.title}`);
  rerenderAfterFeedback();
}

function deleteCurrentRating() {
  if (!state.detailItem) return;
  delete state.ratings[state.detailItem.content_id];
  saveRatings();
  $("#ratingValue").textContent = "None";
  showToast("Personal rating deleted");
  rerenderAfterFeedback();
}

function rerenderAfterFeedback() {
  if (state.latestPayload) renderRecommendations(state.latestPayload);
  renderInterestDistribution();
  renderInterestGrid();
  updateProfile(state.currentUser, state.stats);
}

function escapeHtml(value) {
  return String(value)
    .replaceAll("&", "&amp;")
    .replaceAll("<", "&lt;")
    .replaceAll(">", "&gt;")
    .replaceAll('"', "&quot;")
    .replaceAll("'", "&#039;");
}

function debounce(fn, delay = 250) {
  let timer;
  return (...args) => {
    clearTimeout(timer);
    timer = setTimeout(() => fn(...args), delay);
  };
}

function wait(ms) {
  return new Promise((resolve) => setTimeout(resolve, ms));
}

function showToast(message) {
  const existing = $(".toast");
  if (existing) existing.remove();
  const toast = document.createElement("div");
  toast.className = "toast";
  toast.textContent = message;
  document.body.appendChild(toast);
  setTimeout(() => toast.remove(), 2200);
}

function showRecommendationLaunch(user) {
  const overlay = $("#recommendationLaunch");
  const mbti = getMbtiMeta(user);
  const zodiac = getZodiacMeta(user);
  $("#launchTitle").textContent = `${mbti.code} profile locked`;
  $("#launchSubtitle").textContent = `${mbti.cn} x ${zodiac.cn}: recalculating movie, anime, and game rankings from your selected traits.`;
  $("#launchMbti").textContent = mbti.code;
  $("#launchZodiac").textContent = zodiac.cn;
  overlay.classList.remove("hidden", "launch-exit");
  overlay.classList.add("launch-active");
  return wait(2100);
}

function hideRecommendationLaunch() {
  const overlay = $("#recommendationLaunch");
  overlay.classList.remove("launch-active");
  overlay.classList.add("launch-exit");
  setTimeout(() => overlay.classList.add("hidden"), 360);
}

function allKnownItems() {
  const map = new Map();
  for (const item of [...state.latestItems, ...state.catalogItems]) map.set(item.content_id, item);
  for (const item of [...state.favorites, ...state.history, ...Object.values(state.ratings).map((rating) => rating.item || rating)]) {
    if (item?.content_id && !map.has(item.content_id)) map.set(item.content_id, item);
  }
  return [...map.values()];
}

function hydrateItem(raw) {
  if (!raw) return null;
  return allKnownItems().find((item) => item.content_id === raw.content_id) || raw;
}

function openSection(title, subtitle, html, actionLabel = "Refresh Recommendations", action = () => loadRecommendations(true)) {
  $("#sectionTitle").textContent = title;
  $("#sectionSubtitle").textContent = subtitle;
  $("#sectionBody").innerHTML = html;
  $("#sectionActionBtn").textContent = actionLabel;
  $("#sectionActionBtn").onclick = async () => {
    await action();
    showToast(`${title} updated`);
  };
  $("#sectionModal").classList.remove("hidden");
  bindSectionRows();
}

function itemRow(item, extra = "") {
  return `
    <div class="list-row" data-open-item="${item.content_id}">
      <img src="${typePoster(item)}" alt="" />
      <div>
        <strong>${escapeHtml(item.title)}</strong>
        <span>${translateType(item.type_name)} · ${escapeHtml(item.source_name || "Recomovie")} ${extra}</span>
      </div>
      <em>${Number(item.rating || item.rating_value || 0).toFixed(1)}</em>
    </div>
  `;
}

function pillList(items) {
  return `<div class="community-pills">${items.map((item) => `<span>${escapeHtml(item)}</span>`).join("")}</div>`;
}

function communityItems(tags, limit = 6) {
  const seen = new Set();
  const source = applyClientScores(allKnownItems());
  return source
    .filter((item) => tags.some((tag) => tagMatches(item, tag)))
    .filter((item) => {
      if (seen.has(item.content_id)) return false;
      seen.add(item.content_id);
      return true;
    })
    .sort((a, b) => Number(b.client_score || b.rating || 0) - Number(a.client_score || a.rating || 0))
    .slice(0, limit);
}

function communityFeed(tags) {
  const rows = state.history
    .filter((item) => !tags.length || tags.some((tag) => tagMatches(item, tag)))
    .slice(0, 4)
    .map((item) => itemRow(item, `· ${item.behavior_type || "Activity"}`));
  return rows.length ? `<div class="section-list">${rows.join("")}</div>` : `<div class="community-note">No activity in this circle yet. Watch or favorite matching content to light it up.</div>`;
}

function emptyPanel(text, actionText = "Complete Profile") {
  return `
    <div class="empty-state">
      <p>${text}</p>
      <button class="small-button" data-open-profile>${actionText}</button>
    </div>
  `;
}

function renderFavoritesPanel() {
  const rows = state.favorites.map((item) => itemRow(item, "· Favorited"));
  openSection(
    "Favorites",
    "Click an item to open details, then keep rating to tune recommendations.",
    rows.length ? `<div class="section-list">${rows.join("")}</div>` : emptyPanel("You have not favorited anything yet. Use Favorite on a recommendation card to add it here.", "See Recommendations"),
    "Refresh Recommendations",
  );
}

function renderHistoryPanel() {
  const rows = state.history.map((item) => itemRow(item, `· ${item.behavior_type === "favorite" ? "Favorite" : item.behavior_type === "view" ? "Watch" : "Interaction"}`));
  openSection(
    "History",
    "The system records watch, favorite, and rating feedback for future recommendations.",
    rows.length ? `<div class="section-list">${rows.join("")}</div>` : emptyPanel("No history yet. Click Watch Now or Watch on a recommendation card to record activity.", "Watch Today's Pick"),
  );
}

function renderRatingsPanel() {
  const ratings = Object.values(state.ratings).sort((a, b) => new Date(b.updated_at) - new Date(a.updated_at));
  const rows = ratings.map((rating) =>
    itemRow(
      {
        ...rating.item,
        content_id: rating.content_id,
        rating: rating.rating_value,
        tags: (rating.tags || []).map((tag) => ({ name: tag })),
      },
      `· My rating ${Number(rating.rating_value).toFixed(1)}`
    )
  );
  openSection(
    "My Ratings",
    "Ratings can be added, changed, or deleted. High scores boost similar tags, while low scores lower similar picks.",
    rows.length ? `<div class="section-list">${rows.join("")}</div>` : emptyPanel("You have not rated anything yet. Open any content detail to rate it.", "Open Today's Pick"),
    "Recalculate",
  );
}

function renderRankingPanel() {
  const items = applyClientScores(allKnownItems()).slice(0, 12);
  const rows = items.map((item, index) => itemRow({ ...item, rating: item.client_score || item.rating }, `· Rank #${index + 1}`));
  openSection(
    "Rankings",
    "A dynamic chart built from score, current MBTI / zodiac preferences, rating feedback, and content quality.",
    rows.length ? `<div class="section-list">${rows.join("")}</div>` : emptyPanel("Rankings are waiting for recommendation data.", "Generate Recommendations"),
    "Refresh Rankings",
  );
}

function renderPersonalizedPanel() {
  const mbti = getMbtiMeta();
  const zodiac = getZodiacMeta();
  const signals = state.interestDistribution?.behavior_count ?? 0;
  const rows = distributionRows().slice(0, 5);
  const current = state.latestItems.slice(0, 4);
  openSection(
    "Personalized Center",
    "Control how Recomovie generates recommendations from profile, ratings, watch history, and favorites.",
    `
      <div class="personalized-layout">
        <section class="community-hero-panel">
          <div>
            <h3>Your active recommendation profile</h3>
            <p>${mbti.code} ${mbti.cn} + ${zodiac.cn} zodiac + ${signals} behavior signals are currently used to rank content. Use this center to refresh, tune, or focus the algorithm.</p>
            ${pillList([...new Set([...mbti.suitableTags.slice(0, 4), ...zodiac.preferredTags.slice(0, 4), ...rows.map((row) => row.label)])].slice(0, 9))}
          </div>
          <div class="community-meter">
            <div><span>Profile Vector</span><strong>${mbti.code}</strong></div>
            <div><span>Zodiac Layer</span><strong>${zodiac.cn}</strong></div>
            <div><span>Behavior Signals</span><strong>${signals}</strong></div>
            <div><span>Rated Items</span><strong>${Object.keys(state.ratings).length}</strong></div>
          </div>
        </section>
        <div class="panel-grid personalized-actions">
          <article class="panel-item community-card">
            <h3>Regenerate Mix</h3>
            <p>Request a fresh recommendation round from the backend using your latest behavior and profile vectors.</p>
            <div class="panel-actions"><button data-personalized-action="refresh">Refresh Recommendations</button></div>
          </article>
          <article class="panel-item community-card">
            <h3>Rating Tuning</h3>
            <p>Review saved ratings. High ratings boost similar tags; lower ratings reduce their influence.</p>
            <div class="panel-actions"><button data-nav-action="ratings">Open Ratings</button></div>
          </article>
          <article class="panel-item community-card">
            <h3>Profile Tuning</h3>
            <p>Change MBTI, zodiac, or interest tags when the recommendation direction feels wrong.</p>
            <div class="panel-actions"><button data-open-profile>Adjust Profile</button></div>
          </article>
        </div>
        <section>
          <div class="community-section-title"><h3>Focus by Content Type</h3><span>quick filters</span></div>
          <div class="personalized-type-grid">
            <button data-discover-type="Movie">Movie Focus</button>
            <button data-discover-type="Anime">Anime Focus</button>
            <button data-discover-type="Game">Game Focus</button>
          </div>
        </section>
        <section>
          <div class="community-section-title"><h3>Current Personalized Picks</h3><span>${current.length} shown</span></div>
          ${current.length ? `<div class="section-list">${current.map((item, index) => itemRow(item, `· Personalized #${index + 1}`)).join("")}</div>` : emptyPanel("No personalized picks are loaded yet. Generate recommendations first.", "Generate")}
        </section>
      </div>
    `,
    "Refresh Recommendations",
    async () => {
      await loadRecommendations(true);
      renderPersonalizedPanel();
    },
  );
}

function renderCommunityPanel() {
  const mbti = getMbtiMeta();
  const zodiac = getZodiacMeta();
  const signalCount = state.interestDistribution?.behavior_count ?? 0;
  openSection(
    "Community",
    "Enter a circle to see focused recommendations, recent behavior, and profile-based discussion topics.",
    `
      <div class="panel-grid">
        <article class="panel-item community-card">
          <h3>${mbti.code} Circle</h3>
          <p>${mbti.cn} users are discussing ${mbti.suitableTags.slice(0, 3).join(", ")} content.</p>
          ${pillList(mbti.suitableTags.slice(0, 4))}
          <div class="community-stat"><strong>${communityItems(mbti.suitableTags).length}</strong><span>matched picks</span></div>
          <div class="panel-actions"><button data-community="mbti">Enter Circle</button></div>
        </article>
        <article class="panel-item community-card">
          <h3>${zodiac.cn} Zodiac Channel</h3>
          <p>Trending tags this week: ${zodiac.preferredTags.join(", ")}.</p>
          ${pillList(zodiac.preferredTags.slice(0, 4))}
          <div class="community-stat"><strong>${communityItems(zodiac.preferredTags).length}</strong><span>channel picks</span></div>
          <div class="panel-actions"><button data-community="zodiac">Open Channel</button></div>
        </article>
        <article class="panel-item community-card">
          <h3>Rating Square</h3>
          <p>Every rating feeds your profile distribution and affects the next ranking round.</p>
          ${pillList(distributionRows().slice(0, 4).map((row) => row.label))}
          <div class="community-stat"><strong>${signalCount}</strong><span>behavior signals</span></div>
          <div class="panel-actions"><button data-community="ratings">Visit Square</button></div>
        </article>
      </div>
    `,
    "Refresh Community",
    async () => {
      await loadRecommendations(true);
      renderCommunityPanel();
    },
  );
}

function renderCommunityCircle(kind) {
  const mbti = getMbtiMeta();
  const zodiac = getZodiacMeta();
  const config = {
    mbti: {
      title: `${mbti.code} Circle`,
      subtitle: `${mbti.cn} members gather around ${mbti.suitableTags.slice(0, 3).join(", ")} recommendations.`,
      tags: mbti.suitableTags,
      metric: `${communityItems(mbti.suitableTags).length} matched picks`,
      intro: "This circle groups content by your MBTI preference tags, then ranks it with your ratings and behavior history.",
    },
    zodiac: {
      title: `${zodiac.cn} Zodiac Channel`,
      subtitle: `${zodiac.symbol} ${zodiac.date} · channel topics follow ${zodiac.preferredTags.join(", ")}.`,
      tags: zodiac.preferredTags,
      metric: `${communityItems(zodiac.preferredTags).length} channel picks`,
      intro: "This channel highlights tags linked to your zodiac profile and blends them with your latest actions.",
    },
    ratings: {
      title: "Rating Square",
      subtitle: "A feedback space where ratings, watches, and favorites become public-style activity signals for the demo.",
      tags: distributionRows().map((row) => row.label).filter((label) => label !== "Other"),
      metric: `${state.interestDistribution?.behavior_count ?? 0} behavior signals`,
      intro: "This square visualizes how your saved ratings and behavior signals reshape the next recommendation round.",
    },
  }[kind];
  const picks = kind === "ratings"
    ? Object.values(state.ratings)
        .map((rating) => ({ ...(rating.item || {}), content_id: rating.content_id, rating: rating.rating_value, tags: (rating.tags || []).map((tag) => ({ name: tag })) }))
        .sort((a, b) => Number(b.rating || 0) - Number(a.rating || 0))
        .slice(0, 6)
    : communityItems(config.tags);
  const rows = picks.map((item, index) => itemRow(item, `· Circle #${index + 1}`));
  const distribution = distributionRows().slice(0, 5);
  openSection(
    config.title,
    config.subtitle,
    `
      <div class="community-detail">
        <section class="community-hero-panel">
          <div>
            <h3>${config.metric}</h3>
            <p>${config.intro}</p>
            ${pillList(config.tags.slice(0, 6))}
          </div>
          <div class="community-meter">
            ${distribution.map((row) => `<div><span>${escapeHtml(row.label)}</span><strong>${row.percent}%</strong></div>`).join("")}
          </div>
        </section>
        <section>
          <div class="community-section-title"><h3>Circle Recommendations</h3><span>${picks.length} items</span></div>
          ${rows.length ? `<div class="section-list">${rows.join("")}</div>` : emptyPanel("No matching circle items yet. Refresh recommendations or rate more content.", "Refresh")}
        </section>
        <section>
          <div class="community-section-title"><h3>Recent Activity</h3><span>Behavior linked</span></div>
          ${communityFeed(config.tags)}
        </section>
      </div>
    `,
    "Back to Community",
    async () => renderCommunityPanel(),
  );
}

function renderProfileSummaryPanel() {
  const mbti = getMbtiMeta();
  const zodiac = getZodiacMeta();
  openSection(
    "Profile",
    "Overview of the current account, profile signals, and local feedback data.",
    `
      <div class="panel-grid">
        <article class="panel-item"><h3>${cleanUsername(state.currentUser?.username)}</h3><p>${state.currentUser?.email || "No email provided"}</p><button class="small-button" data-open-profile>Edit Profile</button></article>
        <article class="panel-item"><h3>${mbti.code} · ${mbti.cn}</h3><p>${mbti.keywords.join(" / ")}</p><button class="small-button" data-nav-action="recommend">Generate Recommendations</button></article>
        <article class="panel-item"><h3>${zodiac.symbol} ${zodiac.cn}</h3><p>${zodiac.date} · ${zodiac.keywords.join(" / ")}</p><button class="small-button" data-nav-action="favorites">Favorites</button></article>
      </div>
    `,
    "Refresh Profile",
  );
}

function renderDiscoverPanel() {
  const mbti = getMbtiMeta();
  const zodiac = getZodiacMeta();
  const topSignals = distributionRows().slice(0, 4).map((row) => row.label);
  const featured = applyClientScores(allKnownItems()).slice(0, 5);
  openSection(
    "Discover",
    "Explore recommendation paths without changing your MBTI or zodiac profile.",
    `
      <div class="discover-layout">
        <section class="community-hero-panel">
          <div>
            <h3>Discovery Hub</h3>
            <p>Start from a content type, your personality tags, or your latest behavior signals. This page is for browsing, while Set Up Profile is for editing your profile.</p>
            ${pillList([...new Set([...mbti.suitableTags.slice(0, 3), ...zodiac.preferredTags.slice(0, 3), ...topSignals])].slice(0, 8))}
          </div>
          <div class="community-meter">
            <div><span>MBTI path</span><strong>${mbti.code}</strong></div>
            <div><span>Zodiac path</span><strong>${zodiac.cn}</strong></div>
            <div><span>Behavior signals</span><strong>${state.interestDistribution?.behavior_count ?? 0}</strong></div>
          </div>
        </section>
        <div class="panel-grid">
          <article class="panel-item community-card">
            <h3>Movies</h3>
            <p>Jump into film candidates ranked by rating and your profile signals.</p>
            <div class="panel-actions"><button data-discover-type="Movie">Browse Movies</button></div>
          </article>
          <article class="panel-item community-card">
            <h3>Anime</h3>
            <p>Browse anime candidates connected to your tags and behavior history.</p>
            <div class="panel-actions"><button data-discover-type="Anime">Browse Anime</button></div>
          </article>
          <article class="panel-item community-card">
            <h3>Games</h3>
            <p>Explore game candidates from Steam data and your personality fit.</p>
            <div class="panel-actions"><button data-discover-type="Game">Browse Games</button></div>
          </article>
        </div>
        <section>
          <div class="community-section-title"><h3>Recently Matched</h3><span>${featured.length} items</span></div>
          ${featured.length ? `<div class="section-list">${featured.map((item, index) => itemRow(item, `· Match #${index + 1}`)).join("")}</div>` : emptyPanel("No discovery items are ready yet. Generate recommendations first.", "Generate")}
        </section>
      </div>
    `,
    "Refresh Discover",
    async () => {
      await loadRecommendations(true);
      renderDiscoverPanel();
    },
  );
}

function renderMbtiInsightPanel() {
  const mbti = getMbtiMeta();
  const zodiac = getZodiacMeta();
  const traitLabels = ["Introversion", "Intuition", "Feeling", "Judging", "Energy"];
  openSection(
    "Personality Profile Details",
    `${mbti.code} MBTI and ${zodiac.cn} zodiac signals explain how Recomovie builds your recommendation profile.`,
    `
      <div class="community-detail">
        <section class="community-hero-panel">
          <div>
            <h3>${mbti.code} · ${mbti.cn} Personality</h3>
            <p>${mbti.code} describes how you tend to process stories, pacing, conflict, and emotional tone. Recomovie turns those traits into content tags, then combines them with your zodiac preferences and behavior history.</p>
            ${pillList(mbti.keywords.concat(mbti.suitableTags).slice(0, 8))}
          </div>
          <div class="community-meter">
            ${traitLabels.map((label, index) => `<div><span>${label}</span><strong>${mbti.radar[index]}%</strong></div>`).join("")}
          </div>
        </section>
        <div class="profile-detail-grid">
          <article class="panel-item">
            <h3>MBTI Recommendation Meaning</h3>
            <p>${mbti.cn} profiles usually respond well to ${mbti.suitableTags.slice(0, 4).join(", ")}. These tags raise the base match score before ratings and history rerank the list.</p>
            ${pillList(mbti.suitableTags.slice(0, 6))}
          </article>
          <article class="panel-item">
            <h3>${zodiac.symbol} ${zodiac.cn} Zodiac Signal</h3>
            <p>${zodiac.cn} covers ${zodiac.date}. In this system it works as a softer preference layer, adding weight to ${zodiac.preferredTags.join(", ")} without overriding your actual behavior.</p>
            ${pillList(zodiac.keywords.concat(zodiac.preferredTags).slice(0, 6))}
          </article>
          <article class="panel-item">
            <h3>How the Algorithm Uses Both</h3>
            <p>MBTI builds the main personality vector, zodiac adds mood and theme weights, and actions such as Watch, Favorite, and Rating update the final ranking in real time.</p>
            ${pillList(distributionRows().slice(0, 5).map((row) => row.label))}
          </article>
        </div>
      </div>
    `,
    "Change Profile",
    async () => {
      $("#sectionModal").classList.add("hidden");
      openProfileModal();
    },
  );
}

function renderNoticePanel() {
  openSection(
    "Notifications",
    "Instant feedback from the recommendation system appears here.",
    `
      <div class="section-list">
        <div class="list-row"><img src="/static/assets/hero_recomovie_ai.png" alt="" /><div><strong>Recommendation model updated</strong><span>Ratings, favorites, and watch history immediately affect ranking.</span></div><em>New</em></div>
        <div class="list-row"><img src="/static/assets/poster_game_ai.png" alt="" /><div><strong>Profile completeness reminder</strong><span>Cold-start recommendations become steadier after MBTI, zodiac, and interest tags are complete.</span></div><em>Tip</em></div>
      </div>
    `,
    "Got It",
    async () => $("#sectionModal").classList.add("hidden"),
  );
}

function renderMessagePanel() {
  openSection(
    "Messages",
    "Demo message center for recommendation system notes.",
    `
      <div class="section-list">
        <div class="list-row"><img src="/static/assets/avatar_premium.svg" alt="" /><div><strong>Recomovie Assistant</strong><span>Click Rate on any content card to open details and save a personal rating.</span></div><em>1</em></div>
        <div class="list-row"><img src="/static/assets/hero_recomovie_ai.png" alt="" /><div><strong>Profile Bot</strong><span>Switching MBTI / zodiac rerenders the right profile panels and recommendation list.</span></div><em>2</em></div>
      </div>
    `,
    "Got It",
    async () => $("#sectionModal").classList.add("hidden"),
  );
}

function bindSectionRows() {
  for (const row of $$("[data-open-item]")) {
    row.addEventListener("click", () => {
      const item = hydrateItem({ content_id: Number(row.dataset.openItem) });
      if (item) openDetail(item);
    });
  }
  for (const button of $$("[data-open-profile]")) {
    button.addEventListener("click", () => {
      $("#sectionModal").classList.add("hidden");
      openProfileModal();
    });
  }
  for (const button of $$("[data-nav-action]")) {
    button.addEventListener("click", () => handleNav(button.dataset.navAction));
  }
  for (const button of $$("[data-community]")) {
    button.addEventListener("click", () => renderCommunityCircle(button.dataset.community));
  }
  for (const button of $$("[data-discover-type]")) {
    button.addEventListener("click", async () => {
      $("#sectionModal").classList.add("hidden");
      await selectContentType(button.dataset.discoverType);
    });
  }
  for (const button of $$("[data-personalized-action]")) {
    button.addEventListener("click", async () => {
      if (button.dataset.personalizedAction === "refresh") {
        await loadRecommendations(true);
        renderPersonalizedPanel();
      }
    });
  }
}

async function selectContentType(typeName) {
  const target = state.contentTypes.find((type) => type.type_name === typeName);
  state.selectedType = target?.type_id ? String(target.type_id) : "";
  syncCatalogTypeFilter(state.selectedType);
  for (const button of $$("#typeTabs button")) {
    button.classList.toggle("active", button.dataset.typeId === state.selectedType);
  }
  await loadCatalog({ reset: true });
  await loadRecommendations(false);
  $("#catalog").scrollIntoView({ behavior: "smooth", block: "start" });
}

function handleNav(action, extra = {}) {
  $$(".nav-list a").forEach((link) => link.classList.toggle("active", link.dataset.nav === action || (action === "type" && link.dataset.type === extra.type)));
  if (action === "home") {
    $("#recommendations").scrollIntoView({ behavior: "smooth", block: "start" });
  } else if (action === "type") {
    selectContentType(extra.type);
  } else if (action === "favorites") {
    renderFavoritesPanel();
  } else if (action === "history") {
    renderHistoryPanel();
  } else if (action === "ratings") {
    renderRatingsPanel();
  } else if (action === "recommend") {
    renderPersonalizedPanel();
  } else if (action === "community") {
    renderCommunityPanel();
  } else if (action === "ranking") {
    renderRankingPanel();
  } else if (action === "setup") {
    renderDiscoverPanel();
  }
}

async function loginWith(login, password) {
  setAuthError("");
  const payload = await api("/api/login", {
    method: "POST",
    body: JSON.stringify({ login, password }),
  });
  await enterApp(payload.user, { requireProfileSetup: true });
}

async function registerUser() {
  const payload = await api("/api/register", {
    method: "POST",
    body: JSON.stringify({
      username: $("#registerName").value.trim(),
      email: $("#registerEmail").value.trim(),
      password: $("#registerPassword").value,
      mbti_id: null,
      zodiac_id: null,
    }),
  });
  state.users.push(payload.user);
  await enterApp(payload.user, { requireProfileSetup: true });
}

async function enterApp(user, options = {}) {
  state.currentUser = user;
  state.selectedUser = String(user.user_id);
  loadLocalState();
  localStorage.setItem("recomovie_user", JSON.stringify(user));
  showApp();
  updateProfile(user, state.stats);
  renderInsights();
  if (options.requireProfileSetup) {
    state.latestItems = [];
    state.catalogItems = [];
    state.catalogOffset = 0;
    state.catalogTotal = 0;
    $("#recommendationGrid").innerHTML = "";
    $("#interestGrid").innerHTML = "";
    $("#catalogTable").innerHTML = "";
    $("#catalogCount").textContent = "0 items";
    setSession("Choose your MBTI and zodiac sign to generate recommendations.");
    openProfileModal({ required: true });
    return;
  }
  setSession("Login successful. Generating personalized recommendations...");
  await loadRecommendations(false);
  await loadCatalog({ reset: true });
}

function restoreSavedUser() {
  try {
    const saved = JSON.parse(localStorage.getItem("recomovie_user") || "null");
    if (!saved?.user_id) return null;
    return state.users.find((user) => user.user_id === saved.user_id) || null;
  } catch {
    return null;
  }
}

function bindEvents() {
  $("#showLoginBtn").addEventListener("click", () => toggleAuthMode("login"));
  $("#showRegisterBtn").addEventListener("click", () => toggleAuthMode("register"));

  $("#loginForm").addEventListener("submit", async (event) => {
    event.preventDefault();
    try {
      await loginWith($("#loginName").value, $("#loginPassword").value);
    } catch (error) {
      setAuthError(error.message);
    }
  });

  $("#registerForm").addEventListener("submit", async (event) => {
    event.preventDefault();
    try {
      await registerUser();
    } catch (error) {
      setAuthError(error.message);
    }
  });

  $("#logoutBtn").addEventListener("click", () => {
    state.currentUser = null;
    state.selectedUser = "";
    localStorage.removeItem("recomovie_user");
    showAuth("Logged out. Please choose an account again.");
  });

  $("#refreshBtn").addEventListener("click", () => loadRecommendations(true));
  $("#recommendRefreshBtn").addEventListener("click", () => loadRecommendations(true));
  $("#heroWatchBtn").addEventListener("click", () => {
    if (state.heroItem) logBehavior(state.heroItem, "view");
  });
  $("#heroDetailBtn").addEventListener("click", () => {
    if (state.heroItem) openDetail(state.heroItem);
  });
  for (const link of $$(".nav-list a")) {
    link.addEventListener("click", (event) => {
      event.preventDefault();
      handleNav(link.dataset.nav, { type: link.dataset.type });
    });
  }
  for (const stat of $$(".profile-stats [data-panel]")) {
    stat.addEventListener("click", () => handleNav(stat.dataset.panel));
  }
  $("#noticeBtn").addEventListener("click", renderNoticePanel);
  $("#messageBtn").addEventListener("click", renderMessagePanel);
  $("#miniUserBtn").addEventListener("click", renderProfileSummaryPanel);
  $("#openProfileBtn").addEventListener("click", openProfileModal);
  $("#quickProfileBtn").addEventListener("click", renderMbtiInsightPanel);
  $("#closeProfileBtn").addEventListener("click", () => {
    if (state.needsProfileSetup) {
      showToast("Please complete profile setup before recommendations.");
      return;
    }
    $("#profileModal").classList.add("hidden");
  });
  $("#saveProfileBtn").addEventListener("click", () => saveProfile().catch((error) => alert(error.message)));
  $("#closeDetailBtn").addEventListener("click", () => $("#detailModal").classList.add("hidden"));
  $("#closeSectionBtn").addEventListener("click", () => $("#sectionModal").classList.add("hidden"));
  $("#saveRatingBtn").addEventListener("click", () => saveCurrentRating().catch((error) => showToast(error.message)));
  $("#favoriteDetailBtn").addEventListener("click", () => favoriteCurrentDetail());
  $("#deleteRatingBtn").addEventListener("click", deleteCurrentRating);
  $("#ratingSlider").addEventListener("input", () => {
    $("#ratingValue").textContent = `${Number($("#ratingSlider").value).toFixed(1)} / 10`;
  });
  $("#searchInput").addEventListener("input", debounce(() => loadCatalog({ reset: true })));
  $("#catalogReloadBtn").addEventListener("click", () => loadCatalog({ advance: true }));
  $("#catalogSort").addEventListener("change", () => loadCatalog({ reset: true }));
  $("#catalogTagFilter").addEventListener("change", () => loadCatalog({ reset: true }));
  $("#catalogTypeFilter").addEventListener("change", () => loadCatalog({ reset: true }));
}

async function boot() {
  bindEvents();
  const bootstrap = await api("/api/bootstrap");
  renderBootstrap(bootstrap);
  showAuth();
}

boot().catch((error) => {
  console.error(error);
  showAuth(error.message);
});
