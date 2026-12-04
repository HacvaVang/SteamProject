"use strict";

/* Per-product community hub.
   PHP (app/Helpers/news_hub.php) injects window.HUB = { game, games, news, articles, reviews, posts, ... }.
   Everything shown on this page is read from the MariaDB game_store database:
     - game      the product being viewed (from ?game=<id>), or null to show the product chooser
     - games     every product, used by the chooser and the product switcher
     - news      store announcements for this product (news + game_news tables)
     - articles  published editorial articles + approved comments (product_news tables)
     - reviews   member reviews for this product (reviews table)
     - posts     discussions, screenshots, artwork, videos and guides with their comments
                 (community_posts + community_post_comments tables)
     - csrf / viewer / error  session CSRF token, signed-in user name, and a database error message
   New posts, reviews and comments are saved through /news/post and /news/post-comment. */
var HUB = window.HUB || {};
var GAME = HUB.game || null;
var ALL_GAMES = HUB.games || [];
var TODAY = HUB.today || new Date().toISOString().slice(0, 10);
var ITEMS = [];
var TABS = [
  { k: "All", l: "All" }, { k: "Discussion", l: "Discussions" }, { k: "Screenshot", l: "Screenshots" }, { k: "Artwork", l: "Artwork" },
  { k: "Video", l: "Videos" }, { k: "News", l: "News" }, { k: "Guide", l: "Guides" }, { k: "Review", l: "Reviews" }
];
var KIND_LABEL = { News: "NEWS", Discussion: "DISCUSSION", Artwork: "ARTWORK", Guide: "GUIDE", Review: "REVIEW", Screenshot: "SCREENSHOT", Video: "VIDEO" };

function item(id, kind, title, date, author, replies, lastBy, lastDate, hue, body, extra) {
  var o = { id: id, kind: kind, title: title, date: date, author: author, replies: replies,
            lastBy: lastBy, lastDate: lastDate, hue: hue, body: body, excerpt: body[0] };
  return Object.assign(o, extra || {});
}

function sec(h, p, ul) { return { h: h, p: p, ul: ul || [] }; }

/* ---------- Per-product content (all of it comes from window.HUB) ---------- */
function addDays(dateStr, n) {
  var d = new Date(dateStr + "T00:00:00Z");
  d.setUTCDate(d.getUTCDate() + n);
  return d.toISOString().slice(0, 10);
}
function agoText(days) { return days <= 0 ? "today" : (days === 1 ? "yesterday" : days + " days ago"); }
function daysSince(dateStr) {
  var t = Date.parse(dateStr + "T00:00:00Z"), n = Date.parse(TODAY + "T00:00:00Z");
  return isNaN(t) || isNaN(n) ? 0 : Math.round((n - t) / 86400000);
}

/* The fixed set of guide categories (the same 17 Steam shows under "Popular Categories"). */
var GUIDE_CATS = ["Co-op", "Multiplayer", "Gameplay Basics", "Modding Or Configuration", "Secrets", "Walkthroughs",
  "Game Modes", "Achievements", "Characters", "Weapons", "Workshop", "Maps Or Levels", "Story Or Lore", "Classes",
  "Loot", "Crafting", "Trading"];

function reviewScoreText(score) { return "Rated " + score + " / 5"; }

/* Post text is plain text: blank lines separate paragraphs, a line starting with "## " starts a
   section, and lines starting with "- " are bullet points. */
function parseBody(text) {
  var lines = String(text || "").replace(/\r\n?/g, "\n").split("\n");
  var secs = [], cur = { h: "Introduction", p: [], ul: [] }, para = [];
  function flush() { if (para.length) { cur.p.push(para.join(" ")); para = []; } }
  lines.forEach(function (ln) {
    var t = ln.trim();
    if (/^##\s+/.test(t)) { flush(); secs.push(cur); cur = { h: t.replace(/^##\s+/, ""), p: [], ul: [] }; }
    else if (/^[-*]\s+/.test(t)) { flush(); cur.ul.push(t.replace(/^[-*]\s+/, "")); }
    else if (t === "") { flush(); }
    else { para.push(t); }
  });
  flush();
  secs.push(cur);
  var first = secs[0];
  var hasSections = secs.length > 1;
  var body = first.p.slice();
  if (!hasSections) { body = body.concat(first.ul.map(function (x) { return "\u2022 " + x; })); }
  if (!body.length) { body = [""]; }
  return {
    body: body,
    sections: hasSections ? secs.filter(function (x) { return x.p.length || x.ul.length; }).map(function (x) { return sec(x.h, x.p, x.ul); }) : null
  };
}

function safeCommunityImage(src) { return typeof src === "string" && /^\/public\/uploads\/community\/[A-Za-z0-9._-]+$/.test(src) ? src : ""; }
function safeLink(url) { return typeof url === "string" && /^https?:\/\//i.test(url) ? url : ""; }

/* One community_posts row (from HUB.posts or from /news/post) -> hub item. */
function postToItem(r) {
  var parsed = parseBody(r.body);
  var extra = { likes: 0, postId: r.postId, pinned: !!r.pinned, comments: r.comments || [],
                image: safeCommunityImage(r.image), video: safeLink(r.video) };
  if (r.sub) { extra.sub = r.sub; }
  if (r.cat) { extra.cat = r.cat; }
  if (parsed.sections) { extra.sections = parsed.sections; }
  var o = item(r.id, r.type, r.title, r.date, r.author, extra.comments.length, r.lastBy || r.author,
    r.lastDate || r.date, hueOf(r.title), parsed.body, extra);
  if (r.type === "Discussion") { o.ago = agoText(daysSince(r.date)); }
  return o;
}

function buildItems() {
  var out = [];
  if (!GAME) { return out; }
  var N = GAME.name;

  /* Editorial articles written in /admin/news (published only) */
  (HUB.articles || []).forEach(function (r) {
    out.push(item(r.id, "News", r.title, r.date, r.author, (r.comments || []).length, r.author, r.date,
      hueOf(r.title), [r.excerpt], { likes: 0, articleId: r.articleId, html: r.html, image: r.image, category: r.category, comments: r.comments || [] }));
  });

  /* Store announcements and promotions for this product */
  (HUB.news || []).forEach(function (r) {
    var body = [];
    if (r.discount > 0) {
      var end = r.dateEnd || (r.duration ? addDays(r.date, r.duration) : "");
      var line = N + " was announced at " + r.discount + "% off";
      if (end) { line += end < TODAY ? ". The sale ended on " + fmtDate(end) + "." : ", available until " + fmtDate(end) + "."; }
      else { line += "."; }
      if (end >= TODAY || !end) { line += " Current store price: " + GAME.price + "."; }
      body.push(line);
    } else {
      body.push("Official announcement for " + N + ".");
    }
    if (GAME.description) { body.push(clip(GAME.description, 220)); }
    out.push(item(r.id, "News", r.title, r.date, N + " Team", 0, N + " Team", r.date, hueOf(r.title), body, { sale: r.discount, likes: 0 }));
  });

  /* Member reviews for this product */
  (HUB.reviews || []).forEach(function (r) {
    var paras = (r.text || "No written comment.").split(/\n{2,}/);
    out.push(item(r.id, "Review", r.author + "'s review", r.date, r.author, 0, r.author, r.date, hueOf(r.author),
      paras, { recommended: !!r.recommended, hours: typeof r.hours === "number" ? r.hours : null, score: r.score,
               helpful: r.helpful || 0, funny: 0, likes: 0 }));
  });

  /* Discussions, screenshots, artwork, videos and guides with their comments */
  (HUB.posts || []).forEach(function (r) { out.push(postToItem(r)); });

  var early = (GAME.tags || []).join(" ").toLowerCase().indexOf("early access") !== -1 || (GAME.tags || []).join(" ").toLowerCase().indexOf("truy c\u1eadp s\u1edbm") !== -1;
  SUBS = ["General Discussions", "Looking for Group", "Help & Troubleshooting", early ? "Early Access Feedback" : "Feedback & Suggestions"];
  return out;
}

/* ---------- Product helpers ---------- */
function safeImg(src) { return typeof src === "string" && src.indexOf("/public/assets/") === 0 ? src : ""; }
function safeUpload(src) { return typeof src === "string" && /^\/public\/uploads\/news\/[A-Za-z0-9._-]+$/.test(src) ? src : ""; }

/* Editorial article bodies are HTML written by admins. The server already strips unsafe markup;
   this allow-list pass runs again before anything reaches the DOM. */
var ARTICLE_TAGS = { P: 1, BR: 1, STRONG: 1, B: 1, EM: 1, I: 1, U: 1, H2: 1, H3: 1, UL: 1, OL: 1, LI: 1, BLOCKQUOTE: 1, A: 1, DIV: 1 };
function articleNode(html) {
  var doc = new DOMParser().parseFromString("<div id=\"root\">" + html + "</div>", "text/html");
  function walk(node) {
    Array.prototype.slice.call(node.childNodes).forEach(function (child) {
      if (child.nodeType === 8) { child.remove(); return; }
      if (child.nodeType !== 1) { return; }
      walk(child);
      if (!ARTICLE_TAGS[child.tagName]) { child.replaceWith.apply(child, Array.prototype.slice.call(child.childNodes)); return; }
      var href = child.tagName === "A" ? (child.getAttribute("href") || "").trim() : "";
      Array.prototype.slice.call(child.attributes).forEach(function (a) { child.removeAttribute(a.name); });
      if (child.tagName === "A") {
        if (/^(https?:|mailto:)/i.test(href)) { child.setAttribute("href", href); child.setAttribute("rel", "noopener noreferrer"); child.setAttribute("target", "_blank"); }
        else { child.replaceWith.apply(child, Array.prototype.slice.call(child.childNodes)); }
      }
    });
  }
  var root = doc.getElementById("root");
  walk(root);
  var box = el("div", "articleBody");
  while (root.firstChild) { box.appendChild(root.firstChild); }
  return box;
}
function gameBg(hue) {
  var img = GAME ? safeImg(GAME.image) : "";
  return img ? "linear-gradient(rgba(0,0,0,.15), rgba(0,0,0,.15)), url('" + img + "') center / cover no-repeat" : gradient(hue);
}
function ratingText() {
  return GAME.rating === null || GAME.rating === undefined ? "No ratings yet"
    : Number(GAME.rating).toFixed(1) + " / 5 (" + GAME.reviewCount + (GAME.reviewCount === 1 ? " review)" : " reviews)");
}
function reviewMeta(a) {
  if (typeof a.hours === "number") { return a.hours.toFixed(1) + " hrs on record"; }
  return a.score ? reviewScoreText(a.score) : "";
}

var PAGE_SIZE = 8;
/* Safe DOM helper: always uses textContent, so user input can never inject HTML. */
function el(tag, className, text) {
  var node = document.createElement(tag);
  if (className) { node.className = className; }
  if (text !== undefined) { node.textContent = text; }
  return node;
}
function gradient(hue) {
  return "linear-gradient(135deg, hsl(" + hue + ",55%,38%), hsl(" + ((hue + 40) % 360) + ",60%,20%))";
}
function hueOf(name) {
  var h = 0;
  for (var i = 0; i < name.length; i++) { h = (h * 31 + name.charCodeAt(i)) % 360; }
  return h;
}
function byDate(a, b) { return a.date < b.date ? 1 : (a.date > b.date ? -1 : 0); }
function ofKind(k) { return ITEMS.filter(function (i) { return i.kind === k; }).sort(byDate); }
function hubQuery(params) {
  var sp = new URLSearchParams();
  if (GAME) { sp.set("game", GAME.id); }
  Object.keys(params).forEach(function (k) { if (params[k] !== "" && params[k] !== null && params[k] !== undefined) { sp.set(k, params[k]); } });
  return sp.toString();
}
function detailUrl(i) { return "/news/detail?" + hubQuery({ id: i.id }); }

function buildPost(name, role, date, paragraphs) {
  var post = el("div", "post");
  var author = el("div", "postAuthor");
  var av = el("div", "avatar", name.charAt(0).toUpperCase());
  av.style.background = gradient(hueOf(name));
  author.appendChild(av);
  var info = el("div");
  info.appendChild(el("span", "name", name));
  if (role) { info.appendChild(el("span", "role", role)); }
  author.appendChild(info);
  var body = el("div", "postBody");
  body.appendChild(el("div", "postDate", "Posted: " + date));
  paragraphs.forEach(function (t) { body.appendChild(el("p", "", t)); });
  post.appendChild(author);
  post.appendChild(body);
  return post;
}

/* ---------- Hub page (modeled on a Steam community hub) ---------- */
var state = { type: "All", q: "", page: 1, sort: "", sub: "", cat: "", browse: "", rec: "" };
var SUBS = ["General Discussions", "Looking for Group", "Help & Troubleshooting", "Feedback & Suggestions", "Early Access Feedback"];
var MEDIA_SORTS = [["popular", "Most Popular (All Time)"], ["recent", "Most Recent"]];
var MAG = '<svg viewBox="0 0 24 24" width="18" height="18" aria-hidden="true"><path d="M15.5 14h-.79l-.28-.27A6.47 6.47 0 0 0 16 9.5 6.5 6.5 0 1 0 9.5 16c1.61 0 3.09-.59 4.23-1.57l.27.28v.79l5 4.99L20.49 19l-4.99-5zm-6 0C7.01 14 5 11.99 5 9.5S7.01 5 9.5 5 14 7.01 14 9.5 11.99 14 9.5 14z"/></svg>';
var BUBBLE = '<svg viewBox="0 0 24 24" width="14" height="14" aria-hidden="true"><path d="M21 6h-2v9H6v2c0 .55.45 1 1 1h11l4 4V7c0-.55-.45-1-1-1zm-4 6V3c0-.55-.45-1-1-1H3c-.55 0-1 .45-1 1v14l4-4h10c.55 0 1-.45 1-1z"/></svg>';

function link(over) {
  var s2 = Object.assign({}, state, { page: 1 }, over);
  var sp = new URLSearchParams();
  ["type", "q", "sort", "sub", "cat", "browse", "rec"].forEach(function (k) {
    if (s2[k] && !(k === "type" && s2[k] === "All")) { sp.set(k, s2[k]); }
  });
  if (s2.page > 1) { sp.set("page", s2.page); }
  if (GAME) { sp.set("game", GAME.id); }
  var qs = sp.toString();
  return "/news" + (qs ? "?" + qs : "");
}
function tabUrl(k) { return "/news" + (GAME || k !== "All" ? "?" + hubQuery(k === "All" ? {} : { type: k }) : ""); }
function go(over) { window.location.href = link(over); }

function icon(svg, cls) {
  var sp = el("span", "ic" + (cls ? " " + cls : ""));
  sp.innerHTML = svg; /* static trusted markup, no user input */
  return sp;
}
function counts(a) {
  var c = el("div", "counts");
  var l = el("span", "likeCount");
  l.appendChild(icon(THUMB, "blue"));
  l.appendChild(document.createTextNode(" " + a.likes.toLocaleString("en-US")));
  var b = el("span", "cmtCount");
  b.appendChild(icon(BUBBLE));
  b.appendChild(document.createTextNode(" " + a.replies));
  c.appendChild(l);
  c.appendChild(b);
  return c;
}
function miniAvatar(name) {
  var av = el("div", "miniAv", name.charAt(0).toUpperCase());
  av.style.background = gradient(hueOf(name));
  return av;
}
function selectNode(opts, cur, cb, disabled) {
  var sel = el("select", "dsel");
  opts.forEach(function (o) {
    var op = el("option", "", o[1]);
    op.value = o[0];
    if (o[0] === cur) { op.selected = true; }
    sel.appendChild(op);
  });
  sel.addEventListener("change", function () { cb(sel.value); });
  if (disabled) { sel.disabled = true; }
  return sel;
}
function searchForm(placeholder, cls) {
  var f = el("form", "dsearch" + (cls ? " " + cls : ""));
  f.setAttribute("role", "search");
  var i = el("input");
  i.type = "search"; i.maxLength = 100; i.placeholder = placeholder; i.value = state.q;
  i.setAttribute("aria-label", placeholder);
  var b = el("button");
  b.type = "submit"; b.setAttribute("aria-label", "Search");
  b.innerHTML = MAG;
  f.appendChild(i);
  f.appendChild(b);
  f.addEventListener("submit", function (e) { e.preventDefault(); go({ q: i.value.trim().slice(0, 100) }); });
  return f;
}
function openPost(kind) {
  var sel = document.getElementById("postKind");
  sel.value = kind;
  sel.dispatchEvent(new Event("change"));
  if (window.jQuery) { window.jQuery("#postModal").modal("show"); }
}
function actionButton(label, kind) {
  var b = el("button", "btn btn-dlink", label);
  b.type = "button";
  b.addEventListener("click", function () { openPost(kind); });
  return b;
}
function mediaToolbar(sorts, extraLabel, extraKind) {
  var bar = el("div", "dbar");
  bar.appendChild(el("span", "dlabel", "SHOW"));
  bar.appendChild(selectNode(sorts, state.sort || sorts[0][0], function (v) { go({ sort: v }); }));
  bar.appendChild(searchForm("Search"));
  if (extraLabel) { bar.appendChild(actionButton(extraLabel, extraKind)); }
  return bar;
}
function sortItems(arr, mode) {
  var a = arr.slice();
  if (mode === "recent") { a.sort(byDate); }
  else if (mode === "helpful") { a.sort(function (x, y) { return (y.helpful || 0) - (x.helpful || 0); }); }
  else if (mode === "top") { a.sort(function (x, y) { return (y.rating || 0) - (x.rating || 0); }); }
  else { a.sort(function (x, y) { return (y.likes + y.replies) - (x.likes + x.replies); }); }
  return a;
}
function matches(a) {
  var needle = state.q.toLowerCase();
  return !needle || (a.title + " " + a.body.join(" ")).toLowerCase().indexOf(needle) !== -1;
}
function paginate(arr, size) {
  var pages = Math.max(1, Math.ceil(arr.length / size));
  if (state.page > pages) { state.page = pages; }
  var start = (state.page - 1) * size;
  return { pages: pages, start: start, total: arr.length, shown: arr.slice(start, start + size) };
}
function pagerNode(pages) {
  var box = el("span", "pager");
  if (pages < 2) { return box; }
  function add(label, target, off, cur) {
    var n;
    if (off || cur) { n = el("span", cur ? "current" : "off", label); }
    else { n = el("a", "", label); n.href = link({ page: target }); }
    box.appendChild(n);
  }
  add("<", state.page - 1, state.page === 1, false);
  for (var i = 1; i <= pages; i++) { add(String(i), i, false, i === state.page); }
  add(">", state.page + 1, state.page === pages, false);
  return box;
}
function hasCat(g, name) { return [].concat(g.cats || g.cat || []).indexOf(name) !== -1; }
function section(title, href, node) {
  var box = el("section", "hubSection");
  var head = el("div", "sectionHead");
  head.appendChild(el("h2", "", title));
  var more = el("a", "", "See all");
  more.href = href;
  head.appendChild(more);
  box.appendChild(head);
  box.appendChild(node);
  return box;
}
function emptyNode() { return el("div", "emptyRow", "Nothing here yet."); }

/* --- cards --- */
function thumbBg(a) {
  return a.image ? "url('" + a.image + "') center / cover no-repeat" : gradient(a.hue);
}
function mediaCard(a, h) {
  var card = el("div", "mediaCard");
  var img = el("a", "mediaImg");
  img.href = detailUrl(a);
  img.style.background = thumbBg(a);
  img.style.height = h + "px";
  img.setAttribute("aria-label", a.title);
  if (a.kind === "Video") { img.appendChild(el("span", "playBtn", "\u25B6")); }
  card.appendChild(img);
  var act = el("div", "mediaActions");
  var btns = el("div", "miniBtns");
  var up = el("button", "", "\u25B2"), down = el("button", "", "\u25BC");
  up.type = "button"; down.type = "button";
  up.setAttribute("aria-label", "Like"); down.setAttribute("aria-label", "Dislike");
  up.addEventListener("click", function () { up.classList.toggle("on"); down.classList.remove("on"); });
  down.addEventListener("click", function () { down.classList.toggle("on"); up.classList.remove("on"); });
  btns.appendChild(up);
  btns.appendChild(down);
  act.appendChild(btns);
  act.appendChild(counts(a));
  card.appendChild(act);
  var cap = el("a", "mediaCaption", a.title);
  cap.href = detailUrl(a);
  card.appendChild(cap);
  var by = el("div", "mediaBy");
  by.appendChild(miniAvatar(a.author));
  var t = el("div");
  t.appendChild(el("div", "byName", a.author));
  t.appendChild(el("div", "byLink", "View " + PLURAL[a.kind].toLowerCase()));
  by.appendChild(t);
  card.appendChild(by);
  return card;
}
var PATTERN = [[6], [4, 2], [2, 4], [3, 3]];
function masonryNode(items) {
  var wrap = el("div", "masonry");
  if (!items.length) { wrap.appendChild(emptyNode()); }
  var i = 0, r = 0;
  while (i < items.length) {
    var pat = PATTERN[r % PATTERN.length];
    var n = Math.min(pat.length, items.length - i);
    var weights = n === pat.length ? pat : [6];
    var row = el("div", "mRow");
    for (var k = 0; k < n; k++) {
      var w = weights[k];
      var cell = el("div", "mCell");
      cell.style.flex = w + " 1 0";
      cell.appendChild(mediaCard(items[i + k], w === 6 ? 380 : (w === 3 ? 250 : 300)));
      row.appendChild(cell);
    }
    wrap.appendChild(row);
    i += n; r++;
  }
  return wrap;
}
function newsCard(a) {
  var c = el("div", "newsCard2");
  if (a.pinned) { c.appendChild(el("span", "ncPin", "PINNED")); }
  if (safeUpload(a.image)) {
    var th = el("img", "ncThumb");
    th.src = safeUpload(a.image);
    th.alt = "";
    th.loading = "lazy";
    th.style.cssText = "width:100%;max-height:160px;object-fit:cover;border-radius:3px;margin-bottom:8px";
    c.appendChild(th);
  }
  var t = el("a", "ncTitle", a.title);
  t.href = detailUrl(a);
  c.appendChild(t);
  c.appendChild(el("div", "ncDate", fmtDate(a.date)));
  c.appendChild(el("p", "ncText", a.body.join("\n\n")));
  var foot = el("div", "ncFoot");
  var g = el("div", "ncGame");
  g.appendChild(el("span", "gameIcon"));
  g.appendChild(document.createTextNode(GAME.name));
  foot.appendChild(g);
  foot.appendChild(counts(a));
  c.appendChild(foot);
  return c;
}
function reviewCard(a) {
  var c = el("div", "reviewTile");
  c.appendChild(el("div", "", a.helpful + " people found this review helpful"));
  c.appendChild(el("div", "", a.funny + (a.funny === 1 ? " person" : " people") + " found this review funny"));
  var v = el("div", "rtVerdict");
  var th = el("span", "thumb " + (a.recommended ? "up" : "down"));
  th.innerHTML = THUMB; /* static trusted markup */
  var vt = el("div");
  var vl = el("a", "verdictLink", a.recommended ? "Recommended" : "Not Recommended");
  vl.href = detailUrl(a);
  vt.appendChild(vl);
  vt.appendChild(el("div", "rtHours", reviewMeta(a)));
  v.appendChild(th);
  v.appendChild(vt);
  c.appendChild(v);
  c.appendChild(el("div", "rtPosted", "Posted: " + fmtDate(a.date)));
  c.appendChild(el("div", "rtText", a.body.join("\n\n")));
  var foot = el("div", "rtFoot");
  var by = el("div", "mediaBy");
  by.appendChild(miniAvatar(a.author));
  by.appendChild(el("div", "byName", a.author));
  foot.appendChild(by);
  var cc = el("span", "cmtCount");
  cc.appendChild(icon(BUBBLE));
  cc.appendChild(document.createTextNode(" " + a.replies));
  foot.appendChild(cc);
  c.appendChild(foot);
  return c;
}
function guideRow(a) {
  var row = el("div", "guideRow");
  var th = el("div", "gThumb");
  th.style.background = gradient(a.hue);
  var body = el("div");
  var top = el("div", "gTop");
  var t = el("a", "gTitle", a.title);
  t.href = detailUrl(a);
  top.appendChild(t);
  if (a.rating) {
    var stars = el("span", "stars");
    for (var i = 0; i < 5; i++) { stars.appendChild(el("span", i < Math.round(a.rating) ? "star on" : "star", "\u2605")); }
    top.appendChild(stars);
  }
  body.appendChild(top);
  body.appendChild(el("div", "gBy", "by " + a.author));
  body.appendChild(el("div", "gDesc", a.excerpt));
  row.appendChild(th);
  row.appendChild(body);
  return row;
}

/* --- tab views --- */
function clip(t, n) { return t.length > n ? t.slice(0, n - 1).trim() + "\u2026" : t; }

function discussionCard(a) {
  var c = el("div", "fCard");
  var h = el("h3", "fTitle");
  var l = el("a", "", a.title);
  l.href = detailUrl(a);
  h.appendChild(l);
  c.appendChild(h);
  c.appendChild(el("div", "quoteBox", clip(a.body.join(" "), 230)));
  var who = el("div", "fWho");
  who.appendChild(miniAvatar(a.author));
  var t = el("div", "fWhoText");
  t.appendChild(el("div", "byName", a.author));
  t.appendChild(el("div", "byLink", a.ago || fmtDate(a.lastDate)));
  who.appendChild(t);
  var cc = el("span", "cmtCount");
  cc.appendChild(icon(BUBBLE));
  cc.appendChild(document.createTextNode(" " + a.replies));
  who.appendChild(cc);
  c.appendChild(who);
  c.appendChild(el("div", "spacer"));
  c.appendChild(el("div", "fFoot", a.sub || "General Discussions"));
  return c;
}

function guideCard(a) {
  var c = el("div", "fCard");
  c.appendChild(el("h3", "fTitle", "Guide"));
  var it = el("div", "featItem");
  var th = el("div", "gThumb");
  th.style.background = gradient(a.hue);
  var l = el("a", "", a.title);
  l.href = detailUrl(a);
  it.appendChild(th);
  it.appendChild(l);
  c.appendChild(it);
  c.appendChild(el("p", "fDesc", clip(a.excerpt, 170)));
  c.appendChild(el("div", "spacer"));
  var foot = el("div", "fStatRow");
  if (a.rating) {
    var stars = el("span", "stars");
    for (var i = 0; i < 5; i++) { stars.appendChild(el("span", i < Math.round(a.rating) ? "star on" : "star", "\u2605")); }
    foot.appendChild(stars);
  }
  foot.appendChild(counts(a));
  c.appendChild(foot);
  return c;
}

function feedCard(a, cols) {
  if (a.kind === "Discussion") { return discussionCard(a); }
  if (a.kind === "Guide") { return guideCard(a); }
  if (a.kind === "Review") { return reviewCard(a); }
  if (a.kind === "News") { return newsCard(a); }
  return mediaCard(a, cols === 2 ? 260 : 190);
}

/* Endless scroll: rows of 2 or 3 cards are appended whenever the sentinel nears the viewport. */
var FEED_PATTERN = [2, 3, 2, 2, 3, 2];
function startFeed(content, items) {
  var feed = el("div", "feed");
  var sentinel = el("div", "feedSentinel");
  var status = el("div", "feedStatus");
  content.appendChild(feed);
  content.appendChild(sentinel);
  content.appendChild(status);
  var idx = 0, row = 0, obs = null;

  function loadRows(n) {
    for (var r = 0; r < n && idx < items.length; r++) {
      var cols = FEED_PATTERN[row % FEED_PATTERN.length];
      row++;
      var take = Math.min(cols, items.length - idx);
      var line = el("div", "fRow");
      for (var k = 0; k < take; k++) {
        var cell = el("div", "fCell");
        cell.appendChild(feedCard(items[idx + k], take === 1 ? 2 : cols));
        line.appendChild(cell);
      }
      feed.appendChild(line);
      idx += take;
    }
    status.textContent = idx < items.length ? "Loading more\u2026"
      : (items.length ? "You have reached the end. There is no more content to show." : "Nothing to show yet.");
  }

  loadRows(3);
  if (idx >= items.length) { return; }
  if (!("IntersectionObserver" in window)) { loadRows(items.length); return; }
  obs = new IntersectionObserver(function (entries) {
    if (!entries[entries.length - 1].isIntersecting) { return; }
    loadRows(2);
    obs.unobserve(sentinel);
    if (idx < items.length) { obs.observe(sentinel); } else { obs.disconnect(); }
  }, { rootMargin: "300px" });
  obs.observe(sentinel);
}

function tagChips(tags) {
  var wrap = el("div", "tagChips");
  (tags || []).forEach(function (t) { wrap.appendChild(el("span", "tagChip", t)); });
  return wrap;
}

function renderAll(content) {
  var banner = el("div", "gameBanner");
  var stats = el("div", "bannerStats");
  stats.appendChild(el("span", "green", ratingText()));
  stats.appendChild(el("span", "", ofKind("News").length + " announcements"));
  stats.appendChild(el("span", "", ofKind("Discussion").length + " discussions"));
  banner.appendChild(stats);
  var body = el("div", "bannerBody");
  var cap = el("div", "capsuleBig", safeImg(GAME.image) ? "" : GAME.name);
  cap.style.background = gameBg(215);
  cap.setAttribute("role", "img");
  cap.setAttribute("aria-label", GAME.name);
  var txt = el("div", "bannerText");
  txt.appendChild(el("p", "", clip(GAME.description || "", 420)));
  if ((GAME.tags || []).length) { txt.appendChild(tagChips(GAME.tags)); }
  var price = el("div", "priceRow");
  if (GAME.basePrice) { price.appendChild(el("del", "priceOld", GAME.basePrice)); }
  price.appendChild(el("span", "priceTag" + (GAME.basePrice ? " sale" : ""), GAME.price));
  var store = el("a", "btn btn-dlink", "Visit the Store Page");
  store.href = GAME.storeUrl;
  price.appendChild(store);
  price.appendChild(actionButton("Post to the hub", "Discussion"));
  txt.appendChild(price);
  body.appendChild(cap);
  body.appendChild(txt);
  banner.appendChild(body);
  content.appendChild(banner);

  /* 1. Latest news, directly under the store box */
  var latest = ofKind("News").slice(0, 3);
  var ng = el("div", "nGrid n3");
  latest.forEach(function (a) { ng.appendChild(newsCard(a)); });
  if (!latest.length) { ng.appendChild(el("div", "emptyRow", "No announcements for " + GAME.name + " yet.")); }
  content.appendChild(section("Latest news", tabUrl("News"), ng));

  /* 2. Most popular content, endless scroll */
  content.appendChild(el("p", "popularNote", "Most popular community and official content for " + GAME.name + " this week."));
  content.appendChild(el("hr", "blueRule"));
  var skip = latest.map(function (a) { return a.id; });
  startFeed(content, sortItems(ITEMS.filter(function (i) { return skip.indexOf(i.id) === -1; }), "popular"));
}

/* Shown at /news without a valid ?game=: pick the product whose hub you want. */
function renderChooser(content) {
  var msg = HUB.requested ? "That product could not be found. Pick one below."
    : "Pick a product to see its news, guides, reviews and community discussions.";
  content.appendChild(el("p", "chooserNote", msg));
  var grid = el("div", "chooserGrid");
  ALL_GAMES.forEach(function (g) {
    var card = el("a", "chooserCard");
    card.href = g.hubUrl;
    var img = el("div", "chooserImg");
    img.style.background = safeImg(g.image) ? "url('" + safeImg(g.image) + "') center / cover no-repeat" : gradient(hueOf(g.name));
    card.appendChild(img);
    var info = el("div", "chooserInfo");
    info.appendChild(el("div", "chooserName", g.name));
    info.appendChild(el("div", "mutedText", g.price));
    if ((g.tags || []).length) { info.appendChild(tagChips(g.tags)); }
    card.appendChild(info);
    grid.appendChild(card);
  });
  if (!ALL_GAMES.length) { grid.appendChild(emptyNode()); }
  content.appendChild(grid);
}

function renderDiscussions(content) {
  var list = ITEMS.filter(function (i) { return i.kind === "Discussion" && (!state.sub || i.sub === state.sub) && matches(i); });
  list.sort(function (a, b) { return (b.pinned ? 1 : 0) - (a.pinned ? 1 : 0) || byDate(a, b); });
  var pg = paginate(list, PAGE_SIZE);
  var two = el("div", "twoCol");
  var main = el("div");
  var bar = el("div", "topicBar");
  bar.appendChild(el("span", "", pg.total ? "Showing " + (pg.start + 1) + "-" + (pg.start + pg.shown.length) + " of " + pg.total + " active topics" : "No topics found"));
  bar.appendChild(pagerNode(pg.pages));
  main.appendChild(bar);
  pg.shown.forEach(function (a) {
    var row = el("div", "dRow");
    row.appendChild(el("span", "dIcon", a.locked ? "\u26BF" : (a.pinned ? "\u2605" : "\u2709")));
    var mid = el("div", "dMid");
    var t = el("div");
    if (a.pinned) { t.appendChild(el("span", "pinned", "PINNED: ")); }
    var l = el("a", "dTitle", a.title);
    l.href = detailUrl(a);
    t.appendChild(l);
    mid.appendChild(t);
    mid.appendChild(el("div", "dAuthor", a.author));
    var rc = el("div", "dReplies");
    rc.appendChild(icon(BUBBLE));
    rc.appendChild(document.createTextNode(" " + a.replies));
    row.appendChild(mid);
    row.appendChild(el("div", "dWhen", a.ago || fmtDate(a.lastDate)));
    row.appendChild(rc);
    main.appendChild(row);
  });
  if (!pg.shown.length) { main.appendChild(emptyNode()); }
  var bottom = el("div", "topicBar");
  bottom.appendChild(el("span"));
  bottom.appendChild(pagerNode(pg.pages));
  main.appendChild(bottom);

  var side = el("aside", "sideCol");
  side.appendChild(searchForm("Search discussions", "big"));
  var start = el("button", "btn btn-start btn-block", "Start a New Discussion");
  start.type = "button";
  start.addEventListener("click", function () { openPost("Discussion"); });
  side.appendChild(start);
  var box = el("div", "subBox");
  var head = el("div", "subHead");
  head.appendChild(el("span", "", "SUB FORUMS"));
  head.appendChild(el("span", "", "THREADS"));
  box.appendChild(head);
  [""].concat(SUBS).forEach(function (name) {
    var n = ofKind("Discussion").filter(function (i) { return !name || i.sub === name; }).length;
    var a = el("a", "subItem" + (state.sub === name ? " active" : ""));
    a.href = link({ sub: name });
    a.appendChild(el("span", "", name || "All Discussions"));
    a.appendChild(el("span", "", String(n)));
    box.appendChild(a);
  });
  side.appendChild(box);
  two.appendChild(main);
  two.appendChild(side);
  content.appendChild(two);
}

function renderMedia(content, kind, extraLabel) {
  content.appendChild(mediaToolbar(MEDIA_SORTS, extraLabel, kind));
  var list = sortItems(ofKind(kind).filter(matches), state.sort || "popular");
  var pg = paginate(list, PAGE_SIZE);
  content.appendChild(masonryNode(pg.shown));
  var bar = el("div", "topicBar");
  bar.appendChild(el("span", "", pg.total + " " + PLURAL[kind].toLowerCase()));
  bar.appendChild(pagerNode(pg.pages));
  content.appendChild(bar);
}

function renderNews(content) {
  var bar = el("div", "dbar");
  bar.appendChild(el("span", "dlabel", "SHOW"));
  bar.appendChild(selectNode([["recent", "All News"], ["popular", "Most Popular"]], state.sort || "recent", function (v) { go({ sort: v }); }));
  bar.appendChild(searchForm("Search news"));
  content.appendChild(bar);
  var list = ofKind("News").filter(matches);
  list = state.sort === "popular" ? sortItems(list, "popular") : list.sort(function (a, b) { return (b.pinned ? 1 : 0) - (a.pinned ? 1 : 0) || byDate(a, b); });
  var pg = paginate(list, PAGE_SIZE);
  var grid = el("div", "nGrid");
  pg.shown.forEach(function (a) { grid.appendChild(newsCard(a)); });
  if (!pg.shown.length) { grid.appendChild(emptyNode()); }
  content.appendChild(grid);
  var foot = el("div", "topicBar");
  foot.appendChild(el("span", "", pg.total + " articles"));
  foot.appendChild(pagerNode(pg.pages));
  content.appendChild(foot);
}

function renderGuides(content) {
  var intro = el("div", "guideIntro");
  intro.appendChild(el("span", "", "Browse and rate player-created guides for this game. Or create your own and share your tips with the community."));
  var create = el("button", "btn btn-start", "Create your own");
  create.type = "button";
  create.addEventListener("click", function () { openPost("Guide"); });
  intro.appendChild(create);
  content.appendChild(intro);

  var home = !state.q && !state.cat && !state.browse;
  var guides = ofKind("Guide").filter(function (g) { return (!state.cat || hasCat(g, state.cat)) && matches(g); });
  var two = el("div", "twoCol guides");
  var main = el("div");
  if (home) {
    main.appendChild(el("h2", "gHeading", "Popular Categories (" + GUIDE_CATS.length + ")"));
    var tiles = el("div", "tileGrid");
    GUIDE_CATS.forEach(function (name) {
      var n = ofKind("Guide").filter(function (g) { return hasCat(g, name); }).length;
      var t = el("a", "catTile");
      t.href = link({ cat: name, browse: "popular" });
      var ic = el("div", "catIcon");
      ic.style.background = gradient(hueOf(name));
      var tx = el("div");
      tx.appendChild(el("div", "catName", name));
      tx.appendChild(el("div", "catCount", n + (n === 1 ? " Guide" : " Guides")));
      t.appendChild(ic);
      t.appendChild(tx);
      tiles.appendChild(t);
    });
    main.appendChild(tiles);
  }
  main.appendChild(el("h2", "gHeading", home ? "Popular Guides" : (state.cat ? state.cat + " Guides" : "Guides")));
  var mode = state.browse === "recent" ? "recent" : (state.browse === "top" ? "top" : "popular");
  var sorted = sortItems(guides, mode);
  var pg = paginate(sorted, PAGE_SIZE);
  (home ? sorted.slice(0, 5) : pg.shown).forEach(function (g) { main.appendChild(guideRow(g)); });
  if (!sorted.length) { main.appendChild(emptyNode()); }
  if (!home) {
    var bar = el("div", "topicBar");
    bar.appendChild(el("span", "", pg.total + " guides"));
    bar.appendChild(pagerNode(pg.pages));
    main.appendChild(bar);
  }

  var side = el("aside", "sideCol");
  side.appendChild(searchForm("Search guides", "big"));
  var filt = el("div", "subBox");
  filt.appendChild(el("div", "subHead", "FILTER BY CATEGORY"));
  var fsel = selectNode([["", "All categories"]].concat(GUIDE_CATS.map(function (c) { return [c, c]; })), state.cat,
    function (v) { go({ cat: v, browse: v ? "popular" : "" }); });
  fsel.className = "dsel wide";
  filt.appendChild(fsel);
  side.appendChild(filt);
  var browse = el("div", "subBox");
  browse.appendChild(el("div", "subHead", "BROWSE BY:"));
  [["", "Home"], ["popular", "Most Popular"], ["recent", "Most Recent"]].forEach(function (b) {
    var a = el("a", "subItem" + (state.browse === b[0] && !state.cat ? " active" : ""), b[1]);
    a.href = link({ browse: b[0], cat: "", q: "" });
    browse.appendChild(a);
  });
  side.appendChild(browse);
  var more = el("div", "subBox");
  more.appendChild(el("div", "subHead", "MORE ABOUT GUIDES"));
  more.appendChild(el("div", "promo", "Click here to learn more about Guides"));
  side.appendChild(more);
  two.appendChild(main);
  two.appendChild(side);
  content.appendChild(two);
}

function renderReviews(content) {
  var bar = el("div", "dbar");
  bar.appendChild(el("span", "dlabel", "SHOW"));
  bar.appendChild(selectNode([["helpful", "Most Helpful (All Time)"], ["recent", "Most Recent"]], state.sort || "helpful", function (v) { go({ sort: v }); }));
  bar.appendChild(selectNode([["", "All"], ["yes", "Recommended"], ["no", "Not Recommended"]], state.rec, function (v) { go({ rec: v }); }));
  bar.appendChild(el("span", "dlabel", "LANGUAGE"));
  bar.appendChild(selectNode([["en", "English"]], "en", function () {}, true));
  bar.appendChild(searchForm("Search reviews"));
  content.appendChild(bar);
  var list = ofKind("Review").filter(function (a) {
    return matches(a) && (!state.rec || (state.rec === "yes") === a.recommended);
  });
  var pg = paginate(sortItems(list, state.sort || "helpful"), PAGE_SIZE);
  var grid = el("div", "rvGrid");
  pg.shown.forEach(function (a) { grid.appendChild(reviewCard(a)); });
  if (!pg.shown.length) { grid.appendChild(el("div", "emptyRow", state.q || state.rec ? "No reviews match your filters." : "No reviews for " + GAME.name + " yet. Be the first to write one.")); }
  content.appendChild(grid);
  var foot = el("div", "topicBar");
  foot.appendChild(el("span", "", pg.total + " reviews"));
  foot.appendChild(pagerNode(pg.pages));
  content.appendChild(foot);
}

function render() {
  var content = document.getElementById("hubContent");
  content.textContent = "";
  showHubError(content);
  switch (state.type) {
    case "Discussion": renderDiscussions(content); break;
    case "Screenshot": renderMedia(content, "Screenshot", "Share a screenshot"); break;
    case "Artwork": renderMedia(content, "Artwork", "Upload artwork"); break;
    case "Video": renderMedia(content, "Video", "Upload a video"); break;
    case "News": renderNews(content); break;
    case "Guide": renderGuides(content); break;
    case "Review": renderReviews(content); break;
    default: renderAll(content);
  }
}

function initPostForm() {
  var form = document.getElementById("postForm");
  var err = document.getElementById("postError");
  var kindSel = document.getElementById("postKind");
  var rev = document.getElementById("reviewFields");
  var guideBox = document.getElementById("guideFields");
  var subBox = document.getElementById("discussionFields");
  var videoBox = document.getElementById("videoFields");
  var imageBox = document.getElementById("imageFields");
  var catSel = document.getElementById("postCat");
  var subSel = document.getElementById("postSub");
  var submitBtn = form.querySelector("button[type=submit]");
  GUIDE_CATS.forEach(function (c) { var o = el("option", "", c); o.value = c; catSel.appendChild(o); });
  SUBS.forEach(function (c) { var o = el("option", "", c); o.value = c; subSel.appendChild(o); });
  kindSel.addEventListener("change", function () {
    var k = kindSel.value;
    rev.hidden = k !== "Review";
    guideBox.hidden = k !== "Guide";
    subBox.hidden = k !== "Discussion";
    videoBox.hidden = k !== "Video";
    imageBox.hidden = k === "Review" || k === "Discussion" || k === "Guide";
  });
  form.addEventListener("submit", function (e) {
    e.preventDefault();
    var kind = kindSel.value;
    var title = document.getElementById("postTitle").value.trim();
    var body = document.getElementById("postBody").value.trim();
    var file = document.getElementById("postImage").files[0];
    if (["Discussion", "Artwork", "Screenshot", "Video", "Guide", "Review"].indexOf(kind) === -1) { err.textContent = "Choose a valid type."; return; }
    if (!HUB.viewer) { err.textContent = "Only signed-in members can post."; return; }
    if (title.length < 5 || title.length > 100) { err.textContent = "Title must be 5-100 characters."; return; }
    if (body.length < 10 || body.length > 1000) { err.textContent = "Description must be 10-1000 characters."; return; }
    if (file && (["image/png", "image/jpeg", "image/gif"].indexOf(file.type) === -1 || file.size > 2 * 1024 * 1024)) {
      err.textContent = "Image must be PNG, JPG or GIF and at most 2 MB."; return;
    }
    var data = new FormData();
    data.append("csrf", HUB.csrf || "");
    data.append("game_id", GAME.id);
    data.append("type", kind);
    data.append("title", title);
    data.append("body", body);
    if (kind === "Review") {
      var hrs = parseFloat(document.getElementById("postHours").value);
      if (isNaN(hrs) || hrs < 0 || hrs > 99999) { err.textContent = "Hours played must be between 0 and 99999."; return; }
      data.append("hours", String(hrs));
      data.append("recommended", document.getElementById("postRec").value);
    }
    if (kind === "Guide") {
      if (GUIDE_CATS.indexOf(catSel.value) === -1) { err.textContent = "Choose a valid category."; return; }
      data.append("category", catSel.value);
    }
    if (kind === "Discussion") { data.append("sub", subSel.value); }
    if (kind === "Video") { data.append("video", document.getElementById("postVideo").value.trim()); }
    if (file && !imageBox.hidden) { data.append("image", file); }
    err.textContent = "";
    submitBtn.disabled = true;
    fetch("/news/post", { method: "POST", body: data, credentials: "same-origin" })
      .then(function (r) { return r.json().then(function (j) { return { ok: r.ok && j.ok, j: j }; }); })
      .then(function (res) {
        if (!res.ok) { err.textContent = res.j.message || "Could not save your post."; return; }
        if (res.j.reload) { window.location.reload(); return; }
        ITEMS.push(postToItem(res.j.post));
        form.reset();
        rev.hidden = true; guideBox.hidden = true; videoBox.hidden = true; subBox.hidden = kindSel.value !== "Discussion";
        if (window.jQuery) { window.jQuery("#postModal").modal("hide"); }
        render();
      })
      .catch(function () { err.textContent = "Could not reach the server."; })
      .then(function () { submitBtn.disabled = false; });
  });
  kindSel.dispatchEvent(new Event("change"));
}

function showHubError(content) {
  if (HUB.error) {
    var box = el("p", "errorText", HUB.error);
    box.setAttribute("role", "alert");
    content.appendChild(box);
  }
}

function initList() {
  var params = new URLSearchParams(window.location.search);
  var t = params.get("type");
  state.type = TABS.some(function (x) { return x.k === t; }) ? t : "All";
  state.q = (params.get("q") || "").trim().slice(0, 100);
  var p = parseInt(params.get("page"), 10);
  state.page = isNaN(p) || p < 1 ? 1 : p;
  ["sort", "sub", "cat", "browse", "rec"].forEach(function (k) { state[k] = (params.get(k) || "").slice(0, 40); });

  var title = document.getElementById("gameTitle");
  var tabs = document.getElementById("catTabs");
  if (!GAME) {
    title.textContent = "Community Hubs";
    document.title = "Steam Community :: Hubs";
    tabs.hidden = true;
    showHubError(document.getElementById("hubContent"));
    renderChooser(document.getElementById("hubContent"));
    return;
  }

  ITEMS = buildItems();
  title.textContent = GAME.name;
  document.title = "Steam Community :: " + GAME.name;
  TABS.forEach(function (x) {
    var li = el("li", x.k === state.type ? "active" : "");
    var a = el("a", "", x.l);
    a.href = tabUrl(x.k);
    li.appendChild(a);
    tabs.appendChild(li);
  });
  initSwitcher(state.type === "All" ? {} : { type: state.type });
  initPostForm();
  render();

  var top = el("button", "backTop", "Back to top");
  top.type = "button";
  top.addEventListener("click", function () { window.scrollTo({ top: 0, behavior: "smooth" }); });
  document.body.appendChild(top);
  window.addEventListener("scroll", function () { top.classList.toggle("show", window.scrollY > 600); });
}

/* Dropdown in the hub header to jump to another product's hub. */
function initSwitcher(keep) {
  var headTop = document.querySelector(".hubHeadTop");
  if (!headTop || ALL_GAMES.length < 2) { return; }
  var opts = ALL_GAMES.map(function (g) { return [g.id, g.name]; });
  var sel = selectNode(opts, GAME.id, function (id) {
    var sp = new URLSearchParams({ game: id });
    Object.keys(keep).forEach(function (k) { sp.set(k, keep[k]); });
    window.location.href = "/news?" + sp.toString();
  });
  sel.className = "dsel hubSwitch";
  sel.setAttribute("aria-label", "Switch product hub");
  headTop.insertBefore(sel, headTop.querySelector(".btn-storepage"));
}

/* ---------- Review layout (modeled on a Steam review page) ---------- */
var THUMB = '<svg viewBox="0 0 24 24" width="44" height="44" aria-hidden="true"><path d="M1 21h4V9H1v12zm22-11c0-1.1-.9-2-2-2h-6.31l.95-4.57.03-.32c0-.41-.17-.79-.44-1.06L14.17 1 7.59 7.59C7.22 7.95 7 8.45 7 9v10c0 1.1.9 2 2 2h9c.83 0 1.54-.5 1.84-1.22l3.02-7.05c.09-.23.14-.47.14-.73v-2z"/></svg>';

function renderReview(it, box) {
  var layout = el("div", "reviewLayout");
  var card = el("div", "reviewCard");

  var top = el("div", "reviewTop");
  var capsule = el("div", "capsule");
  capsule.style.background = gameBg(it.hue);
  capsule.appendChild(el("span", "", GAME.name));
  var info = el("div");
  var verdict = el("div", "verdict");
  var thumb = el("span", "thumb " + (it.recommended ? "up" : "down"));
  thumb.innerHTML = THUMB; /* static trusted markup, no user input */
  verdict.appendChild(thumb);
  var vt = el("div");
  vt.appendChild(el("div", "verdictText " + (it.recommended ? "up" : "down"), it.recommended ? "Recommended" : "Not Recommended"));
  vt.appendChild(el("div", "mutedText", reviewMeta(it)));
  verdict.appendChild(vt);
  info.appendChild(verdict);
  top.appendChild(capsule);
  top.appendChild(info);
  card.appendChild(top);

  var body = el("div", "reviewBody");
  body.appendChild(el("div", "postDate", "POSTED: " + it.date));
  it.body.forEach(function (t) { body.appendChild(el("p", "", t)); });
  card.appendChild(body);

  var help = el("div", "reviewHelp");
  help.appendChild(el("p", "", "Was this review helpful?"));
  var helpful = it.helpful, funny = it.funny;
  var hLine = el("div", "mutedText"), fLine = el("div", "mutedText");
  function counts() {
    hLine.textContent = helpful + " people found this review helpful";
    fLine.textContent = funny + " people found this review funny";
  }
  var buttons = [];
  [["Yes", function () { helpful++; }], ["No", function () {}], ["Funny", function () { funny++; }]].forEach(function (b) {
    var btn = el("button", "btn btn-steam", b[0]);
    btn.type = "button";
    btn.addEventListener("click", function () {
      b[1]();
      counts();
      buttons.forEach(function (x) { x.disabled = true; });
    });
    buttons.push(btn);
    help.appendChild(btn);
  });
  counts();
  help.appendChild(hLine);
  help.appendChild(fLine);
  card.appendChild(help);

  var side = el("aside", "reviewSide");
  var av = el("div", "avatar", it.author.charAt(0).toUpperCase());
  av.style.background = gradient(hueOf(it.author));
  side.appendChild(av);
  side.appendChild(el("span", "name", it.author));
  if (typeof it.products === "number") { side.appendChild(el("div", "mutedText", it.products + " products in account")); }
  if (typeof it.reviews === "number") { side.appendChild(el("div", "mutedText", it.reviews + " reviews")); }
  var all = el("a", "", "See all reviews");
  all.href = tabUrl("Review");
  side.appendChild(all);

  layout.appendChild(card);
  layout.appendChild(side);
  box.appendChild(layout);
}

/* ---------- Detail page (modeled on a Steam guide page) ---------- */
var PLURAL = { News: "News", Discussion: "Discussions", Artwork: "Artwork", Guide: "Guides", Review: "Reviews", Screenshot: "Screenshots", Video: "Videos" };
var MONTHS = ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"];
var comments = [], cmtPage = 1, CMT_SIZE = 5, postAuthor = "", favs = 0;

function fmtDate(d) {
  var p = d.split("-");
  return parseInt(p[2], 10) + " " + MONTHS[parseInt(p[1], 10) - 1];
}

function initHead(it) {
  document.getElementById("gameTitle").textContent = GAME.name;
  var tabs = document.getElementById("detailTabs");
  TABS.forEach(function (x) {
    var li = el("li", x.k === it.kind ? "active" : "");
    var a = el("a", "", x.l);
    a.href = tabUrl(x.k);
    li.appendChild(a);
    tabs.appendChild(li);
  });
  initSwitcher({});
  var c = document.getElementById("crumbs");
  c.textContent = "";
  var g = el("a", "", GAME.name); g.href = tabUrl("All");
  var k = el("a", "", PLURAL[it.kind]); k.href = tabUrl(it.kind);
  c.appendChild(g);
  c.appendChild(document.createTextNode(" > "));
  c.appendChild(k);
  c.appendChild(document.createTextNode(" > " + (it.kind === "News" ? it.title : it.author + "'s " + PLURAL[it.kind])));
}

function actionBar() {
  var bar = el("div", "actionBar");
  var chips = el("div", "chips");
  var chipEls = [["\u2605", 4], ["\u2665", 3], ["\u2726", 2]].map(function (a) {
    var c = el("span", "chip", a[0] + " " + a[1]);
    chips.appendChild(c);
    return { node: c, sym: a[0], n: a[1] };
  });
  var row = el("div", "actionRow");
  function btn(label, onClick) {
    var b = el("button", "btn btn-act", label);
    b.type = "button";
    b.addEventListener("click", function () { onClick(b); });
    row.appendChild(b);
    return b;
  }
  var like, dislike;
  like = btn("\u25B2 Like", function (b) { b.classList.toggle("on"); dislike.classList.remove("on"); });
  dislike = btn("\u25BC Dislike", function (b) { b.classList.toggle("on"); like.classList.remove("on"); });
  btn("\u2605 Award", function (b) {
    chipEls[0].n++;
    chipEls[0].node.textContent = chipEls[0].sym + " " + chipEls[0].n;
    b.disabled = true;
  });
  btn("\u2665 Favorite", function (b) {
    var on = b.classList.toggle("on");
    favs += on ? 1 : -1;
    var f = document.getElementById("favCount");
    if (f) { f.textContent = favs; }
    b.textContent = on ? "\u2665 Favorited" : "\u2665 Favorite";
  });
  btn("\u2197 Share", function (b) {
    if (navigator.clipboard) { navigator.clipboard.writeText(window.location.href); }
    b.textContent = "Link copied";
    setTimeout(function () { b.textContent = "\u2197 Share"; }, 2000);
  });
  btn("\u2691 Report", function (b) { b.textContent = "Reported"; b.disabled = true; });
  bar.appendChild(chips);
  bar.appendChild(row);
  return bar;
}

function sideBox(title, className) {
  var b = el("div", "sideBlock" + (className ? " " + className : ""));
  if (title) { b.appendChild(el("h3", "", title)); }
  return b;
}
function kv(k, v, id) {
  var r = el("div", "kv");
  r.appendChild(el("span", "k", k));
  var val = el("span", "v", v);
  if (id) { val.id = id; }
  r.appendChild(val);
  return r;
}

function renderPost(it, box) {
  var isGuide = it.kind === "Guide";
  var isMedia = ["Artwork", "Screenshot", "Video"].indexOf(it.kind) !== -1;
  var hasDesc = isGuide || isMedia;
  favs = 0;

  var head = el("div", "postHead");
  head.id = "overview";
  var top = el("div", "postHeadTop");
  var thumb = el("div", "postThumb");
  thumb.style.background = gradient(it.hue);
  var info = el("div", "postHeadInfo");
  info.appendChild(el("h1", "postTitle", it.title));
  info.appendChild(el("div", "byline", "By " + it.author));
  top.appendChild(thumb);
  top.appendChild(info);
  if (it.rating) {
    var rate = el("div", "rateBox");
    var stars = el("div", "stars");
    for (var i = 0; i < 5; i++) { stars.appendChild(el("span", i < Math.round(it.rating) ? "star on" : "star", "\u2605")); }
    rate.appendChild(stars);
    top.appendChild(rate);
  }
  head.appendChild(top);
  if (hasDesc) { head.appendChild(el("p", "postDesc", it.body[0])); }
  box.appendChild(head);
  box.appendChild(actionBar());

  var grid = el("div", "postGrid");
  var main = el("div", "postMain");
  var side = el("aside", "postSide");

  if (isMedia) {
    var hero = el("div", "hero");
    hero.style.background = thumbBg(it);
    hero.style.height = "320px";
    hero.style.position = "relative";
    if (it.kind === "Video") { hero.appendChild(el("span", "playBtn", "\u25B6")); }
    main.appendChild(hero);
    if (it.video) {
      var vl = el("a", "", "Watch the video");
      vl.href = it.video;
      vl.target = "_blank";
      vl.rel = "noopener noreferrer";
      var vp = el("p", "mutedText");
      vp.appendChild(vl);
      main.appendChild(vp);
    }
  }
  if (it.html && safeUpload(it.image)) {
    var cover = el("img", "articleCover");
    cover.src = safeUpload(it.image);
    cover.alt = it.title;
    cover.style.cssText = "width:100%;max-height:360px;object-fit:cover;border-radius:3px;margin-bottom:12px";
    main.appendChild(cover);
  }
  var anchors = [{ label: "Overview", target: "#overview" }];
  if (it.html) {
    var artWrap = el("section", "sec");
    artWrap.appendChild(articleNode(it.html));
    main.appendChild(artWrap);
  } else if (it.sections) {
    it.sections.forEach(function (sc, n) {
      var wrap = el("section", "sec");
      wrap.id = "sec-" + n;
      wrap.appendChild(el("h2", "", sc.h));
      sc.p.forEach(function (t) { wrap.appendChild(el("p", "", t)); });
      if (sc.ul.length) {
        var ul = el("ul");
        sc.ul.forEach(function (t) { ul.appendChild(el("li", "", t)); });
        wrap.appendChild(ul);
      }
      main.appendChild(el("hr"));
      main.appendChild(wrap);
      anchors.push({ label: sc.h, target: "#sec-" + n });
    });
  } else {
    var wrap2 = el("section", "sec");
    (hasDesc ? it.body.slice(1) : it.body).forEach(function (t) { wrap2.appendChild(el("p", "", t)); });
    main.appendChild(wrap2);
  }
  anchors.push({ label: "Comments", target: "#comments" });
  main.appendChild(document.getElementById("comments"));

  var by = sideBox("Created by");
  var creator = el("div", "creator");
  var av = el("div", "cmtAvatar", it.author.charAt(0).toUpperCase());
  av.style.background = gradient(hueOf(it.author));
  var cn = el("div");
  cn.appendChild(el("div", "creatorName", it.author));
  cn.appendChild(el("div", "mutedText", hueOf(it.author) % 2 ? "Online" : "Offline"));
  creator.appendChild(av);
  creator.appendChild(cn);
  by.appendChild(creator);
  side.appendChild(by);

  var det = sideBox("");
  det.appendChild(kv("Category:", it.kind === "News" ? (it.sale > 0 ? "Sale announcement" : "Announcement") : (it.kind === "Guide" ? ([].concat(it.cats || it.cat || []).join(", ") || "Guide") : it.kind)));
  det.appendChild(kv("Language:", "English"));
  det.appendChild(kv("Posted", fmtDate(it.date)));
  det.appendChild(kv("Updated", fmtDate(it.lastDate)));
  side.appendChild(det);

  var stats = sideBox("");
  stats.appendChild(kv("Comments", String(it.comments ? it.comments.length : 0), "sideCommentCount"));
  side.appendChild(stats);

  if (isGuide) {
    var idx = sideBox("Guide index", "guideIndex");
    var ul2 = el("ul");
    var links = anchors.map(function (an) {
      var li = el("li");
      var a = el("a", "", an.label);
      a.href = an.target;
      li.appendChild(a);
      ul2.appendChild(li);
      return { li: li, target: an.target };
    });
    idx.appendChild(ul2);
    side.appendChild(idx);
    function spy() {
      var cur = 0;
      links.forEach(function (l, n) {
        var t = document.querySelector(l.target);
        if (t && t.getBoundingClientRect().top < 140) { cur = n; }
      });
      links.forEach(function (l, n) { l.li.className = n === cur ? "active" : ""; });
    }
    window.addEventListener("scroll", spy);
    spy();
  }

  grid.appendChild(main);
  grid.appendChild(side);
  box.appendChild(grid);
}

/* ---------- Comments (shared by every post type) ---------- */
function renderComments() {
  var list = document.getElementById("commentList");
  list.textContent = "";
  var pages = Math.max(1, Math.ceil(comments.length / CMT_SIZE));
  if (cmtPage > pages) { cmtPage = pages; }
  comments.slice((cmtPage - 1) * CMT_SIZE, cmtPage * CMT_SIZE).forEach(function (c) {
    var row = el("div", "cmt");
    var av = el("div", "cmtAvatar", c.user.charAt(0).toUpperCase());
    av.style.background = gradient(hueOf(c.user));
    var body = el("div", "cmtBody");
    var name = el("div", "cmtName", c.user);
    if (c.user === postAuthor) { name.appendChild(el("span", "authorTag", "[author]")); }
    body.appendChild(name);
    body.appendChild(el("div", "cmtDate", fmtDate(c.date)));
    body.appendChild(el("div", "cmtText", c.text));
    row.appendChild(av);
    row.appendChild(body);
    list.appendChild(row);
  });
  document.getElementById("commentCount").textContent = comments.length;
  var pg = document.getElementById("commentPager");
  pg.textContent = "";
  if (pages < 2) { return; }
  function add(label, target, off, cur) {
    var n;
    if (off || cur) { n = el("span", cur ? "current" : "off", label); }
    else {
      n = el("a", "", label);
      n.href = "#comments";
      n.addEventListener("click", function (e) { e.preventDefault(); cmtPage = target; renderComments(); });
    }
    pg.appendChild(n);
  }
  add("<", cmtPage - 1, cmtPage === 1, false);
  for (var i = 1; i <= pages; i++) { add(String(i), i, false, i === cmtPage); }
  add(">", cmtPage + 1, cmtPage === pages, false);
}

function addComment(c) {
  comments.push(c);
  cmtPage = Math.ceil(comments.length / CMT_SIZE);
  renderComments();
}

function initArticleComments(it) {
  postAuthor = it.author;
  comments = (it.comments || []).map(function (c) { return { user: c.user, date: c.date, text: c.text }; });
  renderComments();

  var form = document.getElementById("commentForm");
  var text = document.getElementById("commentText");
  var error = document.getElementById("commentError");
  var button = form.querySelector("button[type=submit]");
  form.addEventListener("submit", function (e) {
    e.preventDefault();
    var value = text.value.trim();
    if (value.length < 3) { error.textContent = "Comment must be at least 3 characters."; return; }
    if (value.length > 500) { error.textContent = "Comment must be 500 characters or fewer."; return; }
    if (!HUB.viewer) { error.textContent = "Only signed-in members can comment."; return; }
    error.textContent = "";
    var body = new FormData();
    body.append("article_id", String(it.articleId));
    body.append("content", value);
    body.append("csrf", HUB.csrf || "");
    button.disabled = true;
    fetch("/news/comment", { method: "POST", body: body, credentials: "same-origin" })
      .then(function (r) { return r.json().then(function (j) { return { ok: r.ok && j.ok, j: j }; }); })
      .then(function (res) {
        error.textContent = res.j.message || (res.ok ? "Comment sent." : "Could not send the comment.");
        if (res.ok) { text.value = ""; }
      })
      .catch(function () { error.textContent = "Could not reach the server."; })
      .then(function () { button.disabled = false; });
  });
}

/* Comments on a community post are saved straight to the database and shown at once. */
function initPostComments(it) {
  postAuthor = it.author;
  comments = (it.comments || []).map(function (c) { return { user: c.user, date: c.date, text: c.text }; });
  renderComments();

  var form = document.getElementById("commentForm");
  var text = document.getElementById("commentText");
  var error = document.getElementById("commentError");
  var button = form.querySelector("button[type=submit]");
  form.addEventListener("submit", function (e) {
    e.preventDefault();
    var value = text.value.trim();
    if (value.length < 3) { error.textContent = "Comment must be at least 3 characters."; return; }
    if (value.length > 500) { error.textContent = "Comment must be 500 characters or fewer."; return; }
    if (!HUB.viewer) { error.textContent = "Only signed-in members can comment."; return; }
    error.textContent = "";
    var body = new FormData();
    body.append("post_id", String(it.postId));
    body.append("content", value);
    body.append("csrf", HUB.csrf || "");
    button.disabled = true;
    fetch("/news/post-comment", { method: "POST", body: body, credentials: "same-origin" })
      .then(function (r) { return r.json().then(function (j) { return { ok: r.ok && j.ok, j: j }; }); })
      .then(function (res) {
        if (res.ok && res.j.comment) {
          text.value = "";
          addComment({ user: res.j.comment.user, date: res.j.comment.date, text: res.j.comment.text });
          var side = document.getElementById("sideCommentCount");
          if (side) { side.textContent = comments.length; }
        } else {
          error.textContent = res.j.message || "Could not send the comment.";
        }
      })
      .catch(function () { error.textContent = "Could not reach the server."; })
      .then(function () { button.disabled = false; });
  });
}

function initComments(it) {
  if (it.articleId) { initArticleComments(it); return; }
  if (it.postId) { initPostComments(it); return; }
  /* Store announcements and reviews have no comment storage in the database. */
  document.getElementById("comments").hidden = true;
}

function initArticle() {
  var id = new URLSearchParams(window.location.search).get("id") || "";
  var box = document.getElementById("article");
  box.textContent = "";

  if (!GAME) {
    document.getElementById("gameTitle").textContent = "Community Hubs";
    document.getElementById("comments").hidden = true;
    box.appendChild(el("h1", "topicHeading", "Choose a product first"));
    var chooseMsg = el("p", "mutedText", "Posts belong to a product hub. ");
    var chooseLink = el("a", "", "Browse all product hubs");
    chooseLink.href = "/news";
    chooseMsg.appendChild(chooseLink);
    box.appendChild(chooseMsg);
    return;
  }

  ITEMS = buildItems();
  var it = ITEMS.filter(function (a) { return a.id === id; })[0];
  document.getElementById("gameTitle").textContent = GAME.name;

  if (!it) {
    box.appendChild(el("h1", "topicHeading", "Post not found"));
    var missMsg = el("p", "mutedText", "The post you are looking for does not exist in the " + GAME.name + " hub. ");
    var missLink = el("a", "", "Back to " + GAME.name);
    missLink.href = tabUrl("All");
    missMsg.appendChild(missLink);
    box.appendChild(missMsg);
    document.getElementById("comments").hidden = true;
    return;
  }

  document.title = "Steam Community :: " + it.title;
  initHead(it);
  if (it.kind === "Review") { renderReview(it, box); } else { renderPost(it, box); }
  initComments(it);
}

document.addEventListener("DOMContentLoaded", function () {
  if (document.getElementById("hubContent")) { initList(); }
  if (document.getElementById("article")) { initArticle(); }
});
