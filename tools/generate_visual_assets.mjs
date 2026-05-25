import { mkdirSync, writeFileSync } from "node:fs";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";

const root = dirname(dirname(fileURLToPath(import.meta.url)));
const outDir = join(root, "web/static/assets");
mkdirSync(outDir, { recursive: true });

const palettes = {
  movie: [
    ["#102447", "#7b4cff", "#ff6d7a", "#ffd166"],
    ["#091929", "#2364aa", "#73d2de", "#f4f7fb"],
    ["#171123", "#55286f", "#bc96e6", "#f8d57e"],
    ["#0b132b", "#1c7293", "#7ddf64", "#f2f3d9"],
    ["#1b1b3a", "#693668", "#a74482", "#f84aa7"],
    ["#101820", "#2a9d8f", "#e9c46a", "#f4f1de"],
  ],
  anime: [
    ["#15162c", "#715aff", "#cf5dff", "#ffd6ff"],
    ["#082032", "#2c74b3", "#8ecae6", "#ffb703"],
    ["#1a1a2e", "#e94560", "#ffb4a2", "#f9f7f7"],
    ["#0f172a", "#38bdf8", "#a78bfa", "#f0abfc"],
    ["#1b263b", "#5bc0be", "#fefae0", "#ff7d6e"],
    ["#240046", "#7b2cbf", "#c77dff", "#ffafcc"],
  ],
  game: [
    ["#061a1a", "#00c2a8", "#6e63ff", "#ffd15d"],
    ["#131313", "#39ff14", "#1f7a8c", "#ffffff"],
    ["#0b1026", "#ff5400", "#ffbd00", "#5e60ce"],
    ["#111827", "#22d3ee", "#0ea5e9", "#f8fafc"],
    ["#1a120b", "#d97706", "#facc15", "#fef3c7"],
    ["#071013", "#2ec4b6", "#e71d36", "#ff9f1c"],
  ],
};

function posterSvg(type, index, colors) {
  const [bg, mid, accent, light] = colors;
  const title = type.toUpperCase();
  const symbol = type === "movie" ? "◆" : type === "anime" ? "✦" : "◈";
  return `<svg xmlns="http://www.w3.org/2000/svg" width="500" height="700" viewBox="0 0 500 700">
  <defs>
    <linearGradient id="bg" x1="0" y1="0" x2="1" y2="1">
      <stop offset="0" stop-color="${bg}"/>
      <stop offset=".52" stop-color="${mid}"/>
      <stop offset="1" stop-color="${accent}"/>
    </linearGradient>
    <radialGradient id="glow" cx="${index % 2 ? "70%" : "32%"}" cy="${index % 3 ? "22%" : "38%"}" r="65%">
      <stop offset="0" stop-color="${light}" stop-opacity=".85"/>
      <stop offset=".36" stop-color="${accent}" stop-opacity=".28"/>
      <stop offset="1" stop-color="${bg}" stop-opacity="0"/>
    </radialGradient>
    <filter id="soft"><feGaussianBlur stdDeviation="14"/></filter>
    <pattern id="grain" width="64" height="64" patternUnits="userSpaceOnUse">
      <circle cx="8" cy="11" r="1.5" fill="#fff" opacity=".16"/>
      <circle cx="42" cy="20" r="1" fill="#fff" opacity=".11"/>
      <circle cx="24" cy="50" r="1.2" fill="#fff" opacity=".13"/>
    </pattern>
  </defs>
  <rect width="500" height="700" fill="url(#bg)"/>
  <rect width="500" height="700" fill="url(#glow)"/>
  <rect width="500" height="700" fill="url(#grain)" opacity=".75"/>
  <path d="M-20 ${430 + index * 8} C90 ${350 - index * 12} 156 ${520 + index * 4} 278 ${410 - index * 9} S430 ${350 + index * 18} 530 ${270 + index * 8}" fill="none" stroke="${light}" stroke-opacity=".35" stroke-width="3"/>
  <path d="M-20 ${470 + index * 4} C130 ${390 + index * 9} 210 ${570 - index * 8} 530 ${380 + index * 6}" fill="none" stroke="#fff" stroke-opacity=".18" stroke-width="1.5"/>
  <circle cx="${115 + index * 39 % 250}" cy="${130 + index * 53 % 190}" r="${78 + index * 7}" fill="${light}" opacity=".14" filter="url(#soft)"/>
  <circle cx="${360 - index * 27 % 220}" cy="${450 - index * 31 % 160}" r="${100 - index * 6}" fill="${accent}" opacity=".20" filter="url(#soft)"/>
  <g transform="translate(250 310)">
    <circle r="102" fill="rgba(255,255,255,.08)" stroke="rgba(255,255,255,.22)" stroke-width="2"/>
    <text x="0" y="28" text-anchor="middle" font-family="Inter, Arial, sans-serif" font-size="88" font-weight="900" fill="#fff" opacity=".88">${symbol}</text>
  </g>
  <rect x="34" y="520" width="432" height="118" rx="26" fill="rgba(4,8,18,.42)" stroke="rgba(255,255,255,.15)"/>
  <text x="58" y="568" font-family="Inter, Arial, sans-serif" font-size="38" font-weight="950" fill="#fff">${title}</text>
  <text x="58" y="606" font-family="Inter, Arial, sans-serif" font-size="20" font-weight="800" fill="${light}" opacity=".95">RECOMOVIE VISUAL ${String(index + 1).padStart(2, "0")}</text>
  <rect x="0" y="0" width="500" height="700" fill="none" stroke="rgba(255,255,255,.22)" stroke-width="2"/>
</svg>`;
}

function heroSvg() {
  return `<svg xmlns="http://www.w3.org/2000/svg" width="1800" height="720" viewBox="0 0 1800 720">
  <defs>
    <linearGradient id="sky" x1="0" y1="0" x2="1" y2="1">
      <stop offset="0" stop-color="#070b18"/>
      <stop offset=".45" stop-color="#101f52"/>
      <stop offset=".72" stop-color="#37246f"/>
      <stop offset="1" stop-color="#ef8b69"/>
    </linearGradient>
    <radialGradient id="planet" cx="50%" cy="50%" r="50%">
      <stop offset="0" stop-color="#b6d8ff"/>
      <stop offset=".36" stop-color="#5865d9"/>
      <stop offset=".75" stop-color="#1f2a70"/>
      <stop offset="1" stop-color="#090d1d"/>
    </radialGradient>
    <filter id="blur"><feGaussianBlur stdDeviation="18"/></filter>
    <pattern id="stars" width="120" height="120" patternUnits="userSpaceOnUse">
      <circle cx="12" cy="18" r="1.4" fill="#fff" opacity=".58"/>
      <circle cx="68" cy="42" r="1" fill="#fff" opacity=".32"/>
      <circle cx="104" cy="82" r="1.6" fill="#fff" opacity=".46"/>
      <circle cx="36" cy="96" r=".8" fill="#fff" opacity=".34"/>
    </pattern>
  </defs>
  <rect width="1800" height="720" fill="url(#sky)"/>
  <rect width="1800" height="720" fill="url(#stars)" opacity=".88"/>
  <circle cx="1240" cy="124" r="340" fill="url(#planet)" opacity=".95"/>
  <ellipse cx="1240" cy="128" rx="500" ry="84" fill="none" stroke="#d7c7ff" stroke-width="12" opacity=".38" transform="rotate(-17 1240 128)"/>
  <ellipse cx="1240" cy="128" rx="620" ry="106" fill="none" stroke="#37d6c2" stroke-width="3" opacity=".28" transform="rotate(-17 1240 128)"/>
  <circle cx="290" cy="140" r="180" fill="#6e63ff" opacity=".16" filter="url(#blur)"/>
  <circle cx="1560" cy="490" r="220" fill="#ff7d6e" opacity=".22" filter="url(#blur)"/>
  <path d="M0 600 C240 520 390 570 530 505 C710 420 830 540 990 470 C1160 396 1340 410 1800 320 L1800 720 L0 720 Z" fill="#050812" opacity=".86"/>
  <path d="M0 632 C230 555 430 605 615 532 C806 458 948 575 1140 492 C1320 414 1510 438 1800 365" fill="none" stroke="#b7a6ff" stroke-width="2" opacity=".22"/>
  <path d="M1200 560 l42 -128 l44 128 h-30 l-14 -38 l-14 38z" fill="#0b1020" stroke="#d9d5ff" stroke-opacity=".42"/>
  <circle cx="1242" cy="412" r="16" fill="#d9d5ff" opacity=".9"/>
</svg>`;
}

function avatarSvg() {
  return `<svg xmlns="http://www.w3.org/2000/svg" width="320" height="320" viewBox="0 0 320 320">
  <defs>
    <linearGradient id="a" x1="0" y1="0" x2="1" y2="1"><stop stop-color="#6e63ff"/><stop offset=".55" stop-color="#37d6c2"/><stop offset="1" stop-color="#ff7d6e"/></linearGradient>
    <radialGradient id="b" cx="50%" cy="38%" r="54%"><stop stop-color="#ffffff" stop-opacity=".95"/><stop offset=".5" stop-color="#8b7cff"/><stop offset="1" stop-color="#111827"/></radialGradient>
  </defs>
  <rect width="320" height="320" rx="160" fill="url(#a)"/>
  <circle cx="160" cy="160" r="132" fill="#111827" opacity=".72"/>
  <circle cx="160" cy="116" r="54" fill="url(#b)"/>
  <path d="M72 260c14-58 57-88 88-88s74 30 88 88" fill="#d7d2ff" opacity=".82"/>
  <path d="M70 246c40 28 139 28 180 0" fill="none" stroke="#37d6c2" stroke-width="7" opacity=".55"/>
</svg>`;
}

writeFileSync(join(outDir, "hero_premium.svg"), heroSvg());
writeFileSync(join(outDir, "avatar_premium.svg"), avatarSvg());
for (const [type, variants] of Object.entries(palettes)) {
  variants.forEach((colors, index) => {
    writeFileSync(join(outDir, `poster_${type}_premium_${index + 1}.svg`), posterSvg(type, index, colors));
  });
}

console.log(`Generated premium SVG assets in ${outDir}`);
