// Festival illustrations for the Home greeting card (original artwork,
// drawn as SVG). Rendered to PNG with a white "sticker" edge into
//   passwala/assets/festivals/<key>.png      (the app)
//   admin/backend/public/festivals/<key>.png (the admin picker)
// To change one: edit its SVG here and render again (render.mjs).
// viewBox is 0 0 200 200; keep drawings inside ~12..188 for the edge.

const diya = `
  <g id="diya">
    <path d="M-50 0 Q0 52 50 0 Z" fill="#E8611A"/>
    <path d="M-38 12 Q0 40 38 12" fill="none" stroke="#FFC531" stroke-width="5" stroke-linecap="round" stroke-dasharray="1 11"/>
    <ellipse cx="0" cy="0" rx="50" ry="10" fill="#B8430F"/>
    <ellipse cx="0" cy="-1" rx="38" ry="6" fill="#FFB347"/>
    <path d="M0 -62 C16 -36 14 -10 0 -4 C-14 -10 -16 -36 0 -62 Z" fill="#FF9F1C"/>
    <path d="M0 -42 C8 -28 7 -12 0 -8 C-7 -12 -8 -28 0 -42 Z" fill="#FFF0A8"/>
  </g>`;

const spark = (x, y, s, c) =>
  `<path transform="translate(${x} ${y}) scale(${s})" d="M0 -10 L2.5 -2.5 L10 0 L2.5 2.5 L0 10 L-2.5 2.5 L-10 0 L-2.5 -2.5 Z" fill="${c}"/>`;

const flower = (x, y, r, petal, centre) => {
  let out = `<g transform="translate(${x} ${y})">`;
  for (let i = 0; i < 8; i++) {
    const a = (i * Math.PI) / 4;
    out += `<circle cx="${(Math.cos(a) * r * 0.62).toFixed(1)}" cy="${(Math.sin(a) * r * 0.62).toFixed(1)}" r="${(r * 0.42).toFixed(1)}" fill="${petal}"/>`;
  }
  return `${out}<circle r="${(r * 0.4).toFixed(1)}" fill="${centre}"/></g>`;
};

const burst = (x, y, r, colors) => {
  let out = `<g transform="translate(${x} ${y})" stroke-linecap="round">`;
  for (let i = 0; i < 12; i++) {
    const a = (i * Math.PI) / 6;
    const c = colors[i % colors.length];
    out += `<line x1="${(Math.cos(a) * r * 0.35).toFixed(1)}" y1="${(Math.sin(a) * r * 0.35).toFixed(1)}" x2="${(Math.cos(a) * r).toFixed(1)}" y2="${(Math.sin(a) * r).toFixed(1)}" stroke="${c}" stroke-width="${(r * 0.13).toFixed(1)}"/>`;
    out += `<circle cx="${(Math.cos(a) * r * 1.18).toFixed(1)}" cy="${(Math.sin(a) * r * 1.18).toFixed(1)}" r="${(r * 0.07).toFixed(1)}" fill="${c}"/>`;
  }
  return `${out}</g>`;
};

const chakra = (x, y, r) => {
  let out = `<g transform="translate(${x} ${y})"><circle r="${r}" fill="none" stroke="#1A2A8C" stroke-width="${(r * 0.18).toFixed(1)}"/>`;
  for (let i = 0; i < 12; i++) {
    const a = (i * Math.PI) / 12;
    out += `<line x1="${(-Math.cos(a) * r).toFixed(1)}" y1="${(-Math.sin(a) * r).toFixed(1)}" x2="${(Math.cos(a) * r).toFixed(1)}" y2="${(Math.sin(a) * r).toFixed(1)}" stroke="#1A2A8C" stroke-width="${(r * 0.09).toFixed(1)}"/>`;
  }
  return `${out}<circle r="${(r * 0.2).toFixed(1)}" fill="#1A2A8C"/></g>`;
};

const modak = (x, y) => `
  <g transform="translate(${x} ${y})">
    <path d="M-17 14 Q-20 -6 0 -24 Q20 -6 17 14 Q0 20 -17 14 Z" fill="#FFF1D0" stroke="#E5B76A" stroke-width="2.5"/>
    <path d="M0 -22 L0 14 M-9 -10 Q-10 4 -8 15 M9 -10 Q10 4 8 15" stroke="#E5B76A" stroke-width="2.5" fill="none"/>
  </g>`;

const coin = (x, y, r = 14) => `
  <g transform="translate(${x} ${y})">
    <circle r="${r}" fill="#F6B01E"/><circle r="${r * 0.68}" fill="none" stroke="#C98400" stroke-width="3"/>
  </g>`;

export const ART = {
  diwali: `
    <defs>${diya}</defs>
    <use href="#diya" transform="translate(100 128)"/>
    <use href="#diya" transform="translate(44 160) scale(0.55)"/>
    <use href="#diya" transform="translate(156 160) scale(0.55)"/>
    ${spark(40, 70, 1.3, '#FFC531')}${spark(160, 64, 1.6, '#FFC531')}${spark(138, 30, 0.9, '#FF6A00')}${spark(66, 30, 0.8, '#FF6A00')}`,

  uttarayan: `
    <path d="M100 148 C110 170 140 160 150 186" fill="none" stroke="#8B5A2B" stroke-width="3"/>
    <polygon points="100,22 100,85 50,85" fill="#FF4F8B"/>
    <polygon points="100,22 150,85 100,85" fill="#FFC531"/>
    <polygon points="50,85 100,85 100,148" fill="#1E5BD8"/>
    <polygon points="100,85 150,85 100,148" fill="#2E9E4F"/>
    <path d="M100 22 L100 148 M50 85 L150 85" stroke="#fff" stroke-width="3"/>
    <polygon points="100,146 88,166 112,166" fill="#E53935"/>
    <g transform="translate(160 52) rotate(18) scale(0.42)">
      <polygon points="0,-60 45,0 0,60 -45,0" fill="#FF6A00"/>
      <path d="M0 -60 L0 60 M-45 0 L45 0" stroke="#fff" stroke-width="6"/>
    </g>
    <path d="M160 77 C170 100 180 110 186 140" fill="none" stroke="#8B5A2B" stroke-width="2.5"/>`,

  holi: `
    <circle cx="70" cy="70" r="34" fill="#FF4F8B"/><circle cx="46" cy="48" r="10" fill="#FF4F8B"/><circle cx="98" cy="40" r="8" fill="#FF4F8B"/>
    <circle cx="128" cy="64" r="30" fill="#2E9E4F"/><circle cx="156" cy="42" r="9" fill="#2E9E4F"/>
    <circle cx="100" cy="98" r="28" fill="#FFC531"/><circle cx="148" cy="100" r="22" fill="#1E5BD8"/><circle cx="54" cy="108" r="16" fill="#6C3FD1"/>
    <g transform="translate(0 6)">
      <path d="M28 150 Q52 182 76 150 Z" fill="#C98400"/><path d="M32 150 Q52 128 72 150 Z" fill="#FF4F8B"/>
      <path d="M76 158 Q100 190 124 158 Z" fill="#C98400"/><path d="M80 158 Q100 136 120 158 Z" fill="#2E9E4F"/>
      <path d="M124 150 Q148 182 172 150 Z" fill="#C98400"/><path d="M128 150 Q148 128 168 150 Z" fill="#1E5BD8"/>
    </g>`,

  navratri: `
    <g transform="rotate(-28 100 100)"><rect x="94" y="18" width="12" height="150" rx="6" fill="#E53935"/>
      <rect x="94" y="40" width="12" height="10" fill="#FFC531"/><rect x="94" y="70" width="12" height="10" fill="#2E9E4F"/><rect x="94" y="130" width="12" height="10" fill="#FFC531"/></g>
    <g transform="rotate(28 100 100)"><rect x="94" y="18" width="12" height="150" rx="6" fill="#6C3FD1"/>
      <rect x="94" y="40" width="12" height="10" fill="#FFC531"/><rect x="94" y="70" width="12" height="10" fill="#FF4F8B"/><rect x="94" y="130" width="12" height="10" fill="#FFC531"/></g>
    <rect x="84" y="88" width="32" height="14" rx="4" fill="#A0222E"/>
    <circle cx="100" cy="140" r="44" fill="#A0222E"/>
    <g fill="#FFC531">${[0, 1, 2, 3, 4, 5, 6, 7].map((i) => `<circle cx="${(100 + Math.cos(i * 0.785) * 28).toFixed(1)}" cy="${(140 + Math.sin(i * 0.785) * 28).toFixed(1)}" r="5"/>`).join('')}<circle cx="100" cy="140" r="7"/></g>
    <path d="M100 52 C112 70 110 86 100 90 C90 86 88 70 100 52 Z" fill="#FF9F1C"/>`,

  janmashtami: `
    <g transform="translate(150 40) rotate(28)">
      <path d="M0 0 L0 90" stroke="#2E7D5B" stroke-width="4"/>
      <ellipse cx="0" cy="0" rx="22" ry="30" fill="#18A99B"/><ellipse cx="0" cy="2" rx="13" ry="18" fill="#1E5BD8"/><circle cx="0" cy="4" r="7" fill="#1A2A6C"/>
    </g>
    <circle cx="96" cy="128" r="50" fill="#C0622B"/>
    <rect x="70" y="70" width="52" height="18" rx="6" fill="#A44E1E"/>
    <path d="M66 74 Q72 54 86 62 Q94 46 106 60 Q120 50 126 74 Z" fill="#FFF3D6" stroke="#E8C98F" stroke-width="3"/>
    <path d="M58 128 Q96 150 134 128" stroke="#FFC531" stroke-width="6" fill="none"/>
    <g transform="rotate(-18 100 170)"><rect x="30" y="164" width="150" height="12" rx="6" fill="#8B5A2B"/>
      <circle cx="80" cy="170" r="2.5" fill="#3A2412"/><circle cx="100" cy="170" r="2.5" fill="#3A2412"/><circle cx="120" cy="170" r="2.5" fill="#3A2412"/><circle cx="140" cy="170" r="2.5" fill="#3A2412"/>
      <path d="M44 164 L40 186 M50 164 L50 188" stroke="#E53935" stroke-width="4"/></g>`,

  ganesh: `
    <ellipse cx="100" cy="160" rx="78" ry="18" fill="#F6B01E"/><ellipse cx="100" cy="156" rx="64" ry="11" fill="#FFD36B"/>
    ${modak(64, 136)}${modak(100, 136)}${modak(136, 136)}${modak(82, 104)}${modak(118, 104)}${modak(100, 72)}
    ${flower(30, 112, 20, '#FF8A1F', '#E8611A')}${flower(170, 112, 20, '#FFC531', '#FF8A1F')}
    <path d="M16 150 Q30 128 40 150 M156 150 Q170 128 184 150" stroke="#2E9E4F" stroke-width="4" fill="none"/>`,

  raksha: `
    <path d="M14 100 Q50 88 70 100 M130 100 Q150 112 186 100" stroke="#E53935" stroke-width="7" fill="none" stroke-linecap="round"/>
    <path d="M14 100 L8 124 M14 100 L22 124" stroke="#E53935" stroke-width="4"/><circle cx="8" cy="128" r="5" fill="#FFC531"/><circle cx="22" cy="128" r="5" fill="#FFC531"/>
    <path d="M186 100 L178 124 M186 100 L194 124" stroke="#E53935" stroke-width="4"/><circle cx="178" cy="128" r="5" fill="#FFC531"/><circle cx="194" cy="128" r="5" fill="#FFC531"/>
    ${flower(100, 100, 50, '#FFC531', '#E53935')}
    ${flower(100, 100, 26, '#FF4F8B', '#FFF0A8')}
    <circle cx="100" cy="100" r="7" fill="#1E5BD8"/>`,

  republic: `
    <line x1="100" y1="16" x2="100" y2="58" stroke="#6B4A2B" stroke-width="4"/>
    <rect x="100" y="16" width="44" height="10" fill="#FF9933"/><rect x="100" y="26" width="44" height="10" fill="#fff" stroke="#ddd" stroke-width="1"/><rect x="100" y="36" width="44" height="10" fill="#138808"/>
    ${chakra(122, 31, 4)}
    <rect x="44" y="56" width="112" height="18" rx="3" fill="#D99A5B"/>
    <rect x="52" y="74" width="96" height="94" fill="#E9B47A"/>
    <path d="M78 168 L78 118 Q100 92 122 118 L122 168 Z" fill="#8C5A2E"/>
    <rect x="58" y="80" width="84" height="8" fill="#D99A5B"/>
    <rect x="34" y="168" width="132" height="12" rx="3" fill="#C98552"/>`,

  independence: `
    <rect x="44" y="24" width="7" height="160" rx="3" fill="#6B4A2B"/><circle cx="47.5" cy="22" r="6" fill="#F6B01E"/>
    <path d="M51 32 Q90 18 120 32 T168 32 L168 58 Q130 44 100 58 T51 58 Z" fill="#FF9933"/>
    <path d="M51 58 Q90 44 120 58 T168 58 L168 84 Q130 70 100 84 T51 84 Z" fill="#FFFFFF" stroke="#E6E6E6" stroke-width="1"/>
    <path d="M51 84 Q90 70 120 84 T168 84 L168 110 Q130 96 100 110 T51 110 Z" fill="#138808"/>
    ${chakra(108, 71, 10)}
    <path d="M150 168 Q146 150 152 134" stroke="#8B5A2B" stroke-width="2" fill="none"/><ellipse cx="152" cy="124" rx="13" ry="16" fill="#FF9933"/>
    <path d="M176 172 Q174 156 178 146" stroke="#8B5A2B" stroke-width="2" fill="none"/><ellipse cx="178" cy="136" rx="11" ry="14" fill="#138808"/>`,

  vasant: `
    <circle cx="100" cy="66" r="30" fill="#FFC531"/>
    ${[0, 1, 2, 3, 4, 5, 6, 7].map((i) => { const a = i * 0.785; return `<line x1="${(100 + Math.cos(a) * 40).toFixed(1)}" y1="${(66 + Math.sin(a) * 40).toFixed(1)}" x2="${(100 + Math.cos(a) * 52).toFixed(1)}" y2="${(66 + Math.sin(a) * 52).toFixed(1)}" stroke="#FF9F1C" stroke-width="6" stroke-linecap="round"/>`; }).join('')}
    <path d="M50 186 Q54 150 46 120 M100 186 L100 130 M150 186 Q146 150 156 122" stroke="#2E9E4F" stroke-width="5" fill="none"/>
    <path d="M100 160 Q120 140 132 150 Q118 166 100 160 Z M100 168 Q80 150 68 160 Q82 176 100 168 Z" fill="#43B05C"/>
    ${flower(46, 116, 22, '#FFD43B', '#E8961A')}${flower(100, 124, 26, '#FFE066', '#E8961A')}${flower(156, 118, 22, '#FFD43B', '#E8961A')}`,

  shivratri: `
    <path d="M58 22 A34 34 0 1 0 98 70 A26 26 0 1 1 58 22 Z" fill="#FFE08A"/>
    <rect x="96" y="56" width="9" height="128" rx="4" fill="#8E97A8"/>
    <path d="M100 18 L110 50 L100 62 L90 50 Z" fill="#B7C0CF"/>
    <path d="M70 34 Q70 66 100 66 Q130 66 130 34 L122 40 Q122 58 100 58 Q78 58 78 40 Z" fill="#B7C0CF"/>
    <polygon points="78,98 122,98 100,118" fill="#C8763A"/><polygon points="78,138 122,138 100,118" fill="#C8763A"/>
    <rect x="76" y="94" width="48" height="7" rx="3" fill="#E53935"/><rect x="76" y="135" width="48" height="7" rx="3" fill="#E53935"/>
    <path d="M122 120 Q140 126 146 142" stroke="#8B5A2B" stroke-width="3" fill="none"/><circle cx="148" cy="146" r="6" fill="#8B5A2B"/>
    <path d="M150 54 Q166 40 176 54 Q166 66 150 54 Z M150 54 Q156 32 172 28 Q170 48 150 54 Z M150 54 Q134 40 126 46 Q138 62 150 54 Z" fill="#2E9E4F"/>`,

  ramnavami: `
    <circle cx="100" cy="84" r="46" fill="#FFB020"/>
    ${[...Array(12).keys()].map((i) => { const a = i * 0.5236; return `<polygon points="${(100 + Math.cos(a - 0.12) * 52).toFixed(1)},${(84 + Math.sin(a - 0.12) * 52).toFixed(1)} ${(100 + Math.cos(a) * 72).toFixed(1)},${(84 + Math.sin(a) * 72).toFixed(1)} ${(100 + Math.cos(a + 0.12) * 52).toFixed(1)},${(84 + Math.sin(a + 0.12) * 52).toFixed(1)}" fill="#FF8A1F"/>`; }).join('')}
    <path d="M70 34 Q30 84 70 134" stroke="#8B3A1A" stroke-width="9" fill="none" stroke-linecap="round"/>
    <line x1="70" y1="34" x2="70" y2="134" stroke="#5A2A10" stroke-width="2.5"/>
    <line x1="58" y1="84" x2="160" y2="84" stroke="#5A2A10" stroke-width="5"/>
    <polygon points="160,74 182,84 160,94" fill="#E53935"/>
    <path d="M58 84 L48 74 M58 84 L48 94" stroke="#E53935" stroke-width="5"/>
    <g transform="translate(100 168)">
      <path d="M0 0 Q-10 -30 0 -44 Q10 -30 0 0 Z" fill="#FF6FA0"/><path d="M0 0 Q-30 -20 -36 -34 Q-12 -30 0 0 Z" fill="#FF4F8B"/>
      <path d="M0 0 Q30 -20 36 -34 Q12 -30 0 0 Z" fill="#FF4F8B"/><ellipse cx="0" cy="2" rx="40" ry="7" fill="#2E9E4F"/>
    </g>`,

  gandhi: `
    <circle cx="100" cy="100" r="62" fill="none" stroke="#B07A45" stroke-width="7"/>
    ${[...Array(8).keys()].map((i) => { const a = i * 0.785; return `<line x1="100" y1="100" x2="${(100 + Math.cos(a) * 60).toFixed(1)}" y2="${(100 + Math.sin(a) * 60).toFixed(1)}" stroke="#B07A45" stroke-width="4"/>`; }).join('')}
    <circle cx="100" cy="100" r="9" fill="#8B5A2B"/>
    <circle cx="66" cy="106" r="26" fill="#EAF6FF" stroke="#2B2B2B" stroke-width="7"/>
    <circle cx="134" cy="106" r="26" fill="#EAF6FF" stroke="#2B2B2B" stroke-width="7"/>
    <path d="M92 102 Q100 94 108 102" stroke="#2B2B2B" stroke-width="6" fill="none"/>
    <path d="M40 100 L18 88 M160 100 L182 88" stroke="#2B2B2B" stroke-width="6" stroke-linecap="round"/>`,

  dussehra: `
    <path d="M40 186 Q30 160 48 146 Q50 162 62 166 Q58 140 80 128 Q80 152 96 160 Q98 136 118 130 Q114 152 130 162 Q140 142 156 146 Q150 160 166 186 Z" fill="#FF8A1F"/>
    <path d="M62 186 Q60 170 72 162 Q76 174 86 176 Q88 160 100 154 Q104 170 116 174 Q122 160 136 164 Q134 176 140 186 Z" fill="#FFC531"/>
    <rect x="70" y="82" width="60" height="72" rx="8" fill="#C62828"/>
    <path d="M70 100 L130 100 M70 122 L130 122" stroke="#FFC531" stroke-width="5"/>
    <circle cx="100" cy="62" r="20" fill="#F0B48A"/><circle cx="62" cy="70" r="13" fill="#E4A27A"/><circle cx="138" cy="70" r="13" fill="#E4A27A"/>
    <polygon points="82,46 88,30 94,42 100,24 106,42 112,30 118,46" fill="#F6B01E"/>
    <path d="M92 70 Q100 76 108 70" stroke="#3A2412" stroke-width="3" fill="none"/>
    <line x1="186" y1="20" x2="128" y2="78" stroke="#5A2A10" stroke-width="5"/><polygon points="128,78 132,62 144,74" fill="#5A2A10"/>
    <path d="M186 20 L194 14 M186 20 L180 12" stroke="#E53935" stroke-width="5"/>`,

  dhanteras: `
    <path d="M70 52 Q100 30 130 52 L124 66 L76 66 Z" fill="#2E9E4F"/>
    <path d="M58 56 Q74 36 86 58 M142 56 Q126 36 114 58" fill="#43B05C"/>
    <rect x="72" y="62" width="56" height="16" rx="6" fill="#D9930F"/>
    <path d="M60 80 Q40 140 72 166 L128 166 Q160 140 140 80 Z" fill="#F6B01E"/>
    <path d="M52 112 Q100 128 148 112" stroke="#C98400" stroke-width="5" fill="none"/>
    ${coin(42, 168)}${coin(70, 182)}${coin(130, 182)}${coin(160, 168)}${coin(28, 144, 11)}${coin(172, 142, 11)}
    ${spark(36, 50, 1.2, '#FFC531')}${spark(170, 40, 1.4, '#FFC531')}`,

  saalmubarak: `
    ${[...Array(12).keys()].map((i) => `<ellipse cx="100" cy="36" rx="14" ry="30" fill="${['#FF4F8B', '#FF8A1F', '#6C3FD1'][i % 3]}" transform="rotate(${i * 30} 100 100)"/>`).join('')}
    ${[...Array(8).keys()].map((i) => `<ellipse cx="100" cy="62" rx="11" ry="22" fill="${i % 2 ? '#FFC531' : '#2E9E4F'}" transform="rotate(${i * 45 + 22.5} 100 100)"/>`).join('')}
    <circle cx="100" cy="100" r="22" fill="#E53935"/>${flower(100, 100, 18, '#FFC531', '#FF6A00')}
    ${[...Array(16).keys()].map((i) => `<circle cx="${(100 + Math.cos(i * 0.3927) * 88).toFixed(1)}" cy="${(100 + Math.sin(i * 0.3927) * 88).toFixed(1)}" r="4.5" fill="#1E5BD8"/>`).join('')}`,

  bhaidooj: `
    <circle cx="100" cy="112" r="78" fill="#D9930F"/><circle cx="100" cy="112" r="68" fill="#F6B01E"/>
    <circle cx="100" cy="112" r="56" fill="none" stroke="#FFD36B" stroke-width="4" stroke-dasharray="3 9"/>
    <g transform="translate(100 102) scale(0.55)">${diya.replace('id="diya"', '')}</g>
    <circle cx="62" cy="132" r="15" fill="#B71C1C"/><circle cx="62" cy="132" r="10" fill="#E53935"/>
    <circle cx="138" cy="132" r="15" fill="#C9C2B0"/><circle cx="138" cy="132" r="10" fill="#FFF8E8"/>
    <circle cx="90" cy="158" r="9" fill="#FF8A1F"/><circle cx="108" cy="160" r="9" fill="#FF8A1F"/><circle cx="99" cy="148" r="9" fill="#FF9F1C"/>
    ${flower(52, 86, 10, '#FF4F8B', '#FFC531')}${flower(150, 88, 10, '#FF4F8B', '#FFC531')}`,

  christmas: `
    <polygon points="100,26 138,78 62,78" fill="#2E9E4F"/>
    <polygon points="100,50 150,116 50,116" fill="#25913F"/>
    <polygon points="100,82 164,154 36,154" fill="#1F8A42"/>
    <rect x="90" y="154" width="20" height="22" fill="#8B5A2B"/>
    <path d="M72 96 Q100 108 128 96 M58 134 Q100 150 142 134" stroke="#FFC531" stroke-width="4" fill="none"/>
    <circle cx="86" cy="70" r="6" fill="#E53935"/><circle cx="116" cy="88" r="6" fill="#1E5BD8"/><circle cx="76" cy="122" r="7" fill="#FFC531"/>
    <circle cx="124" cy="124" r="7" fill="#E53935"/><circle cx="100" cy="136" r="6" fill="#FF4F8B"/>
    <polygon points="100,8 105,20 118,20 108,28 112,40 100,32 88,40 92,28 82,20 95,20" fill="#FFC531"/>
    <rect x="136" y="150" width="40" height="32" rx="3" fill="#E53935"/><rect x="152" y="150" width="8" height="32" fill="#FFC531"/>
    <path d="M156 150 Q142 136 148 132 Q156 134 156 150 Q170 136 164 132 Q156 134 156 150" fill="#FFC531"/>`,

  newyear: `
    ${burst(100, 72, 46, ['#FF4F8B', '#FFC531', '#1E5BD8', '#2E9E4F'])}
    ${burst(46, 50, 24, ['#FF8A1F', '#6C3FD1'])}
    ${burst(158, 44, 22, ['#18A99B', '#FF4F8B'])}
    <polygon points="30,186 60,128 88,156" fill="#6C3FD1"/><path d="M60 128 L88 156" stroke="#FFC531" stroke-width="5"/>
    <rect x="96" y="134" width="8" height="16" rx="2" fill="#FF4F8B" transform="rotate(30 100 142)"/>
    <rect x="120" y="150" width="8" height="16" rx="2" fill="#FFC531" transform="rotate(-20 124 158)"/>
    <circle cx="146" cy="138" r="5" fill="#2E9E4F"/><circle cx="110" cy="176" r="5" fill="#1E5BD8"/>
    <rect x="150" y="170" width="8" height="16" rx="2" fill="#FF8A1F" transform="rotate(50 154 178)"/>`,

  celebrate: `
    <rect x="52" y="96" width="96" height="80" rx="6" fill="#FF6A00"/>
    <rect x="44" y="80" width="112" height="24" rx="6" fill="#FF8A1F"/>
    <rect x="92" y="80" width="16" height="96" fill="#FFC531"/>
    <path d="M100 80 Q72 52 80 46 Q96 46 100 80 Q128 52 120 46 Q104 46 100 80" fill="#FFC531" stroke="#E8961A" stroke-width="2"/>
    ${spark(40, 50, 1.3, '#FF4F8B')}${spark(160, 56, 1.5, '#1E5BD8')}${spark(150, 20, 0.9, '#2E9E4F')}${spark(56, 20, 0.9, '#6C3FD1')}
    <rect x="24" y="130" width="8" height="16" rx="2" fill="#2E9E4F" transform="rotate(30 28 138)"/>
    <rect x="168" y="120" width="8" height="16" rx="2" fill="#FF4F8B" transform="rotate(-30 172 128)"/>`,
};

/** Seeded festival name -> picture. */
export const FESTIVAL_ART = {
  'Christmas': 'christmas', 'New Year': 'newyear', 'Uttarayan': 'uttarayan', 'Republic Day': 'republic',
  'Vasant Panchami': 'vasant', 'Maha Shivratri': 'shivratri', 'Holi': 'holi', 'Ram Navami': 'ramnavami',
  'Independence Day': 'independence', 'Raksha Bandhan': 'raksha', 'Janmashtami': 'janmashtami',
  'Ganesh Chaturthi': 'ganesh', 'Navratri': 'navratri', 'Gandhi Jayanti': 'gandhi', 'Dussehra': 'dussehra',
  'Dhanteras': 'dhanteras', 'Diwali': 'diwali', 'Gujarati New Year': 'saalmubarak', 'Bhai Dooj': 'bhaidooj',
};

/** A full SVG with the white sticker edge and a soft shadow. */
export function stickerSvg(key, size = 512) {
  return `<svg xmlns="http://www.w3.org/2000/svg" viewBox="-6 -6 212 212" width="${size}" height="${size}">
  <defs><filter id="stk" x="-15%" y="-15%" width="130%" height="130%">
    <feMorphology in="SourceAlpha" operator="dilate" radius="5" result="d"/>
    <feFlood flood-color="#ffffff"/><feComposite in2="d" operator="in" result="w"/>
    <feGaussianBlur in="d" stdDeviation="3.5" result="b"/><feOffset in="b" dy="3" result="bo"/>
    <feFlood flood-color="#000000" flood-opacity="0.22"/><feComposite in2="bo" operator="in" result="sh"/>
    <feMerge><feMergeNode in="sh"/><feMergeNode in="w"/><feMergeNode in="SourceGraphic"/></feMerge>
  </filter></defs>
  <g filter="url(#stk)">${ART[key]}</g></svg>`;
}
