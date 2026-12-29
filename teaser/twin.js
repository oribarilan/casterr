"use strict";
// The twin's screens: SF Symbols, the fixed content, and the builders. Loaded by index.html before its script.
// Uses $ and lerp from index.html, which exist by the time these functions run.

// Pixel sizes of the symbol PNGs, which assets.swift renders at 160 pt. A symbol is then 1em = 1pt of font size.
const symbolSizes = {"airplayaudio":[190,188],"bookmark.fill":[170,202],"bookmark":[170,202],"cellularbars":[252,169],"checkmark":[181,165],"chevron.down":[181,110],"chevron.left":[121,169],"chevron.right":[121,169],"clock":[191,191],"ellipsis":[179,62],"gearshape":[200,200],"gobackward.15":[191,207],"goforward.30":[191,207],"list.bullet":[204,149],"minus.circle":[191,191],"moon.zzz":[188,214],"pause.fill":[144,165],"play.fill":[148,168],"speaker.wave.2.fill":[236,170],"square.and.arrow.up":[184,222],"square.stack.fill":[181,229],"square.stack":[181,229],"star.fill":[210,200],"text.badge.plus":[204,179],"tray":[227,167],"waveform":[192,198],"wifi":[211,161],"xmark":[168,158]};
const symbol = (name) => {
  const [w, h] = symbolSizes[name] || [160, 160];
  return `<span class="sym" style="--src:url('assets/symbols/${name}.png');width:${w / 160}em;height:${h / 160}em"></span>`;
};

// ---------- The twin's screens, built once from fixed text. ----------
// Teaser content. ?calibrate swaps in the content of the store screenshots, for a pixel diff.
const art = (show) => `assets/art/${show}.jpg`;
const teaserContent = {
  queue: {
    inbox: 3,
    rows: [
      { id: "queue-the-daily", show: "the-daily", star: true, symbol: "waveform", label: "Playing", status: ["Downloaded"], title: "The Race to Build a Better Battery", date: "Today", length: "19 min left" },
      { id: "queue-up-first", show: "up-first", star: true, status: ["Downloaded"], title: "Budget Deadline, Winter Storm Warning, Playoff Picture", date: "Today", length: "14:02" },
      { id: "queue-radiolab", show: "radiolab", star: true, status: ["Downloaded"], title: "The Almost Perfect Match", date: "Yesterday", length: "54:35" },
      { id: "queue-99-invisible", show: "99-invisible", star: true, title: "Lawyer Up", date: "4 days ago", length: "50:30" },
      { id: "queue-planet-money", show: "planet-money", title: "Why the price of eggs keeps jumping", date: "Today", length: "24:51" },
    ],
  },
  inbox: {
    // The top card and the episodes that take the card after it, then the rows under "Also new".
    cards: [
      { id: "card-planet-money", show: "planet-money", showTitle: "Planet Money", title: "Why the price of eggs keeps jumping", date: "Today", length: "24:51", summary: "Bird flu, big buyers and a supply chain with no slack. We follow one carton of eggs from the farm to your fridge, and count who gets paid along the way." },
      { id: "card-pod-save-america", show: "pod-save-america", showTitle: "Pod Save America", title: "The Week in Washington", date: "Today", length: "1:12:40", summary: "The week's biggest fights in Congress, what they mean for next year, and a listener question about the budget deadline." },
      { id: "card-crime-junkie", show: "crime-junkie", showTitle: "Crime Junkie", title: "MISSING: The Hiker on Cedar Ridge", date: "Yesterday", released: "4 Dec 2026", length: "47:12", summary: "A day hike, a missing hiker, and the trail cameras that tell a different story about the last hour anyone saw her." },
    ],
    rows: [
      { id: "inbox-pod-save-america", show: "pod-save-america", title: "The Week in Washington", date: "Today", length: "1:12:40" },
      { id: "inbox-crime-junkie", show: "crime-junkie", title: "MISSING: The Hiker on Cedar Ridge", date: "Yesterday", length: "47:12" },
      { id: "inbox-dateline", show: "dateline", title: "The Last Ride Home", date: "4 days ago", released: "1 Dec 2026", length: "1:24:05" },
    ],
  },
  mini: { show: "the-daily", title: "The Race to Build a Better Battery", showTitle: "The Daily" },
  // The tint is ArtworkTint of The Daily's art; the bottom is the tint mixed with 45% black in OKLab, as SwiftUI does.
  nowPlaying: { show: "the-daily", title: "The Race to Build a Better Battery", showTitle: "The Daily", date: "Today", notes: "Solid-state batteries promise a phone that lasts for days. So why are they so hard to build, and who will get there first? A look inside the labs.", elapsed: "9:47", remaining: "-18:53", progress: 0.341, tint: ["rgb(20, 80, 89)", "rgb(4, 31, 35)"],
    // 28:40 long. It plays chapter 3 at 9:47; the teaser jumps to chapter 4.
    chapters: [["0:00", "Cold open"], ["2:41", "Why batteries wear out"], ["6:15", "The lithium squeeze"], ["12:05", "Solid-state cells"],
      ["18:30", "Who's building them"], ["24:10", "When you can buy one"]],
    chapter: 2, chapterFraction: 0.606, minutesLeft: 2,
    jump: { chapter: 3, elapsed: "12:05", remaining: "-16:35", progress: 0.4215 } },
};
const calibrateContent = {
  queue: {
    inbox: 4,
    rows: [
      { id: "queue-radiolab", show: "radiolab", symbol: "waveform", label: "Playing", status: ["Downloaded"], title: "The Almost Perfect Match", date: "4 Dec 2026", length: "54:35" },
      { id: "queue-99-invisible", show: "99-invisible", status: ["Downloaded"], title: "100 Objects #27: Desert Storm Trading Cards", date: "4 Dec 2026", length: "39:30" },
      { id: "queue-99-invisible-2", show: "99-invisible", status: ["Downloaded"], title: "Lawyer Up", date: "1 Dec 2026", length: "50:30" },
      { id: "queue-radiolab-2", show: "radiolab", title: "Bliss", date: "27 Nov 2026", length: "51:11" },
    ],
  },
  inbox: {
    cards: [{ id: "card-planet-money", show: "planet-money", showTitle: "Planet Money", title: "How Warren Buffett actually got rich", date: "5 Dec 2026", length: "20:18", summary: "Behind the Midwestern aphorisms, and love of Cherry Coke, Warren Buffett was a ruthless capitalist, maybe the most famous one of our age." }],
    rows: [
      { id: "inbox-the-indicator", show: "the-indicator", title: "Is America’s creative class shrinking?", date: "4 Dec 2026", length: "8:57" },
      { id: "inbox-up-first", show: "up-first", title: "Senators Grill Jensen Huang, AI Threat to Encryption, Strait Of Hormuz", date: "4 Dec 2026", length: "12:14" },
    ],
  },
  mini: { show: "radiolab", title: "The Almost Perfect Match", showTitle: "Radiolab" },
  // The UI test's "17 Chapter Pill" screenshot.
  nowPlaying: { show: "atp", title: "723: The Musicians Are Hungry", showTitle: "Accidental Tech Podcast", date: "5 days ago", notes: "Pre-show: Casey learns about how BEVs work • 🗣️ New ATP Member’s special: ATP Movie Club: The Pirates of Silicon Valley", elapsed: "0:03", remaining: "-2:07:21", progress: 0, tint: ["rgb(20, 19, 17)", "rgb(3, 3, 3)"],
    chapters: [["0:00", "Casey learns about EV “range”"], ...Array(20).fill(["", ""])], chapter: 0, chapterFraction: 0.008, minutesLeft: 6 },
};

function episodeRow(e) {
  const status = [
    e.star ? symbol("star.fill") : "",
    e.symbol ? `<span class="label icon">${symbol(e.symbol)}</span>` : "",
    [e.label && `<span class="label word">${e.label}</span>`, ...(e.status || [])].filter(Boolean).join(" · "),
  ].join("");
  // An Inbox row has a slot for the countdown note.
  return `<div class="row" id="${e.id}" data-show="${e.show}" data-released="${e.released || ""}">
    <img class="art" src="${art(e.show)}" alt="">
    <div class="details">
      ${status ? `<div class="status">${status}</div>` : ""}
      <div class="title">${e.title}</div>
      <div class="meta"><span>${e.date}</span><span>${e.length}</span>${e.note ? `<span class="note"></span>` : ""}</div>
    </div>
  </div>`;
}

/** The Inbox card, as EpisodeRow's card face, with the Queue and Remove stamps that show while it is dragged.
 * The first card is on top and sets the height; the cards after it wait underneath, hidden. */
function inboxCard(c, i, cards) {
  return `<div class="face${i ? " later" : ""}" id="${c.id}" data-show="${c.show}" data-released="${c.released || ""}" style="z-index:${cards.length - i}">
    <div class="top">
      <img class="art" src="${art(c.show)}" alt="">
      <div class="details">
        <div class="show">${c.showTitle}</div>
        <div class="title">${c.title}</div>
        <div class="meta"><span>${c.date}</span><span>${c.length}</span><span class="note"></span></div>
      </div>
    </div>
    <div class="summary">${c.summary}</div>
    <div class="stamp queue">${symbol("text.badge.plus")}Queue</div>
    <div class="stamp remove">${symbol("minus.circle")}Remove</div>
  </div>`;
}

/**
 * Cassy in a 124 by 96.72 box, as CassyView draws her. Idle face by default; add class "cheer" for her cheer. The
 * teaser's guide also uses "worried", and moves her pupils with --look-x and --look-y.
 */
function cassy(id = "", cheer = false) {
  const ink = "var(--on-tangerine)";
  const eye = (cx) => `<circle cx="${cx}" cy="42" r="11" fill="var(--cream)" stroke="${ink}" stroke-width="3"/>
    <g class="pupil"><circle cx="${cx}" cy="42.5" r="6.2" fill="${ink}"/><circle cx="${cx + 2.2}" cy="40" r="2" fill="#FFF"/></g>`;
  return `<svg class="cassy${cheer ? " cheer" : ""}"${id ? ` id="${id}"` : ""} viewBox="0 -4 124 96.72" aria-hidden="true">
    <g class="hop" fill="none" stroke-linecap="round" stroke-linejoin="round">
      <path class="cheer-only" d="M4 6L7 11M116 6L113 11M12 2L13 6M108 2L107 6" stroke="var(--tangerine)" stroke-width="2.5"/>
      <rect x="13" y="19" width="104" height="66" rx="16" fill="var(--tangerine)"/>
      <rect x="8" y="14" width="104" height="66" rx="16" fill="var(--cream)" stroke="${ink}" stroke-width="4"/>
      <rect x="19" y="23" width="82" height="36" rx="9" stroke="${ink}" stroke-width="3"/>
      <path d="M42 80L46 74H74L78 80" stroke="${ink}" stroke-width="2.5" opacity="0.55"/>
      <g class="idle-only"><g class="eyes">${eye(42)}${eye(78)}</g><path class="smile" d="M52 66Q60 72 68 66" stroke="${ink}" stroke-width="3"/></g>
      <g class="worried-only"><path d="M33 30L47 26M87 30L73 26" stroke="${ink}" stroke-width="3"/><ellipse cx="60" cy="68" rx="4.5" ry="5.5" fill="${ink}"/></g>
      <g class="cheer-only">
        <path class="eyes" d="M33 46Q42 36 51 46M69 46Q78 36 87 46" stroke="${ink}" stroke-width="3.2"/>
        <path d="M48 62Q60 74 72 62Z" fill="${ink}"/>
      </g>
    </g>
  </svg>`;
}

/** The chapter pill as NowPlayingView draws it: the title, "· 3 of 6" and a chevron. With a jump, a second label holds the
 * chapter it jumps to; the class "jumped" shows it. */
function chapterPill(np) {
  if (!np.chapters) return `<div id="np-chapter"></div>`;
  const label = (i, cls) => `<span class="label ${cls}"><b>${np.chapters[i][1]}</b><span class="of">· ${i + 1} of ${np.chapters.length}</span>${symbol("chevron.right")}</span>`;
  return `<div id="np-chapter"><span class="fill"></span>${label(np.chapter, "now")}${np.jump ? label(np.jump.chapter, "next") : ""}</div>`;
}

/** The chapter list sheet at its medium height: each row a progress bar, played ones faint, the playing one tangerine with
 * its minutes left. */
function chapterList(np) {
  if (!np.chapters) return "";
  const rows = np.chapters.map(([time, title], i) => {
    const playing = i === np.chapter, played = i < np.chapter, fill = played ? 1 : playing ? np.chapterFraction : 0;
    return `<div class="ch-row${playing ? " playing" : ""}${played ? " played" : ""}" id="ch-row-${i}" style="--f:${fill}">
      <span class="fill"></span><span class="spk">${symbol("speaker.wave.2.fill")}</span><span class="time">${time}</span>
      <span class="name">${title}${playing ? `<span class="left">${np.minutesLeft} min left</span>` : ""}</span></div>`;
  }).join("");
  return `<div id="np-chapters"><div class="grabber"></div><div class="title">Chapters</div><div class="ch-list">${rows}</div></div>`;
}

function buildScreens(c) {
  const q = c.queue, ib = c.inbox, np = c.nowPlaying;
  $("#screens").innerHTML = `
  <!-- Queue -->
  <div class="screen" id="queue">
    <div class="navbtn trailing" id="queue-gear">${symbol("gearshape")}</div>
    <h1 class="large-title">Queue</h1>
    <div class="list"><div class="group">
      <div class="link-row" id="queue-inbox"><span class="icon">${symbol("tray")}</span><span class="count">Inbox · <span id="queue-inbox-count">${q.inbox}</span> new</span><span class="chev">${symbol("chevron.right")}</span></div>
      ${q.rows.map(episodeRow).join("")}
    </div></div>
  </div>

  <!-- Inbox -->
  <div class="screen" id="inbox">
    <div class="navbtn leading" id="inbox-back">${symbol("chevron.left")}</div>
    <h1 class="large-title">Inbox</h1>
    <div id="day-clock" class="glass">${symbol("clock")}<span id="day-clock-n">Day 1</span></div>
    <div class="list" id="inbox-list">
      <div class="inbox-card" id="inbox-card">
        <div class="behind"></div>
        ${ib.cards.map(inboxCard).join("")}
      </div>
      <div class="section-header" id="inbox-also">Also new · ${ib.rows.length}</div>
      <div class="group">${ib.rows.map((r) => episodeRow({ ...r, note: true })).join("")}</div>
      <div class="section-footer" id="inbox-footer">Unplayed episodes are removed after <span class="link" id="inbox-days">14 days ›</span></div>
    </div>
    <div id="inbox-empty">
      ${cassy("cassy", false)}
      <h2>Inbox zero!</h2>
      <p>Everything's sorted. Go stretch your legs.</p>
    </div>
  </div>

  <!-- Mini player and tab bar, shared by the tabs -->
  <div id="chrome">
    <div id="miniplayer" class="glass">
      <img class="art" src="${art(c.mini.show)}" alt="">
      <div class="text"><div class="t">${c.mini.title}</div><div class="s">${c.mini.showTitle}</div></div>
      <div class="meter"><i style="--level:42%"></i><i style="--level:30%"></i></div><span class="mini-play">${symbol("play.fill")}</span>
    </div>
    <div id="tabbar" class="glass">
      <div class="tab selected" id="tab-queue"><span class="icon">${symbol("list.bullet")}</span>Queue</div>
      <div class="tab" id="tab-shows"><span class="icon">${symbol("square.stack.fill")}</span>Shows</div>
      <div class="tab" id="tab-bookmarks"><span class="icon">${symbol("bookmark.fill")}</span>Bookmarks</div>
    </div>
  </div>

  <!-- Now Playing -->
  <div id="sheet-dim"></div>
  <div id="now-playing" style="--tint-top:${np.tint[0]};--tint-bottom:${np.tint[1]}">
    <div class="grabber"></div>
    <div class="np-round" style="right:18px">${symbol("square.and.arrow.up")}</div>
    <img id="np-art" src="${art(np.show)}" alt="">
    <div id="np-title">${np.title}</div>
    <div id="np-show">${np.showTitle} · ${np.date}</div>
    <div id="np-notes"><span class="words">${np.notes}</span><span class="more">more</span></div>
    ${chapterPill(np)}
    <div id="np-scrub" style="--p:${np.progress}"><div class="track"></div><div class="fill"></div><div id="np-thumb"></div></div>
    <div id="np-times"><span id="np-elapsed">${np.elapsed}</span><span id="np-remaining">${np.remaining}</span></div>
    <div class="np-transport">
      ${symbol("gobackward.15")}
      <div id="np-play"><div class="meter"><i style="--level:45%"></i><i style="--level:35%"></i></div>${symbol("play.fill")}</div>
      ${symbol("goforward.30")}
    </div>
    <div class="np-controls">
      <div class="speed">1.0×</div>
      <div id="np-boost">${symbol("waveform")}</div>
      <div id="np-bookmark">${symbol("bookmark")}</div>
      <div id="np-sleep">${symbol("moon.zzz")}</div>
      <div id="np-airplay">${symbol("airplayaudio")}</div>
    </div>
    ${chapterList(np)}
    <div class="home-indicator"></div>
  </div>

  <!-- "Bookmarked at" toast -->
  <div id="bookmark-toast">${cassy("", true)}<span class="text">Bookmarked at 12:05<span id="toast-note" data-text="Solid-state cells could double a phone's battery life."></span></span><span class="action">Add Note</span></div>
  `;
}

/** SF Rounded's default tracking from its trak table, in 1/2048 em by point size, as iOS applies it and Chrome doesn't. */
const trak = [[6, 174], [9, 130], [10, 116], [11, 104], [12, 92], [13, 80], [14, 70], [15, 60], [16, 52], [17, 45], [20, 37], [22, 32], [28, 26], [32, 24], [36, 22], [50, 14], [64, 6], [80, 0]];
function tracking(size) {
  const i = trak.findIndex(([s]) => s >= size);
  if (i <= 0) return (i === 0 ? trak[0][1] : 0) / 2048;
  const [[s0, v0], [s1, v1]] = [trak[i - 1], trak[i]];
  return lerp(v0, v1, (size - s0) / (s1 - s0)) / 2048;
}
/** Adds SF Rounded's tracking for each element's size to its letter-spacing. Run once. */
function applyTracking(root) {
  // Read every element before writing any, so no element sees its parent's new spacing.
  const plan = [root, ...root.querySelectorAll("*")].map((el) => [el, getComputedStyle(el)])
    .filter(([, css]) => css.fontFamily.includes("Casterr Rounded"))
    .map(([el, css]) => [el, tracking(parseFloat(css.fontSize)) * parseFloat(css.fontSize) + (parseFloat(css.letterSpacing) || 0)]);
  for (const [el, px] of plan) el.style.letterSpacing = `${px.toFixed(3)}px`;
}
