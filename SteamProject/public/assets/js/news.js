"use strict";

/* Per-product community hub.
   PHP (app/Helpers/news_hub.php) injects window.HUB = { game, games, news, articles, reviews, posts, ... }.
   Everything shown on this page is read from the MariaDB game_store database:
     - game      the product being viewed (from ?game=<id>), or null to show the product chooser
     - games     every product, used by the product chooser
     - news      store announcements for this product (news + game_news tables)
     - articles  published editorial articles + approved comments (product_news tables)
     - reviews   member reviews for this product (reviews table)
     - posts     community posts with their comments, all shown under "Community"
                 (community_posts + community_post_comments tables)
     - csrf / viewer / error  session CSRF token, signed-in user name, and a database error message
   Comments are saved through /news/comment (articles) and /news/post-comment (community posts). */
var HUB = window.HUB || {};
var GAME = HUB.game || null;
var ALL_GAMES = HUB.games || [];
var TODAY = HUB.today || new Date().toISOString().slice(0, 10);
var ITEMS = [];
/* One tab only: every post (news, reviews, community posts) is shown in the same "Community" feed. */
var TABS = [{ k: "All", l: "Community" }];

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

/* One community_posts row (from HUB.posts) -> hub item. Every community post has kind "Community". */
function postToItem(r) {
  var parsed = parseBody(r.body);
  var extra = { postId: r.postId, pinned: !!r.pinned, comments: r.comments || [],
                image: safeCommunityImage(r.image), video: safeLink(r.video) };
  if (parsed.sections) { extra.sections = parsed.sections; }
  var o = item(r.id, "Community", r.title, r.date, r.author, extra.comments.length, r.lastBy || r.author,
    r.lastDate || r.date, hueOf(r.title), parsed.body, extra);
  o.ago = agoText(daysSince(r.date));
  return o;
}

function buildItems() {
  var out = [];
  if (!GAME) { return out; }
  var N = GAME.name;

  /* Editorial articles written in /admin/news (published only) */
  (HUB.articles || []).forEach(function (r) {
    out.push(item(r.id, "News", r.title, r.date, r.author, (r.comments || []).length, r.author, r.date,
      hueOf(r.title), [r.excerpt], { articleId: r.articleId, html: r.html, image: r.image, category: r.category, comments: r.comments || [] }));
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
    out.push(item(r.id, "News", r.title, r.date, N + " Team", 0, N + " Team", r.date, hueOf(r.title), body, { sale: r.discount }));
  });

  /* Member reviews for this product */
  (HUB.reviews || []).forEach(function (r) {
    var paras = (r.text || "No written comment.").split(/\n{2,}/);
    out.push(item(r.id, "Review", r.author + "'s review", r.date, r.author, 0, r.author, r.date, hueOf(r.author),
      paras, { recommended: !!r.recommended, hours: typeof r.hours === "number" ? r.hours : null, score: r.score,
               helpful: r.helpful || 0 }));
  });

  /* Community posts with their comments */
  (HUB.posts || []).forEach(function (r) { out.push(postToItem(r)); });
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

/* ---------- Hub page (modeled on a Steam community hub) ---------- */
var state = { q: "" };
var MAG = '<svg viewBox="0 0 24 24" width="18" height="18" aria-hidden="true"><path d="M15.5 14h-.79l-.28-.27A6.47 6.47 0 0 0 16 9.5 6.5 6.5 0 1 0 9.5 16c1.61 0 3.09-.59 4.23-1.57l.27.28v.79l5 4.99L20.49 19l-4.99-5zm-6 0C7.01 14 5 11.99 5 9.5S7.01 5 9.5 5 14 7.01 14 9.5 11.99 14 9.5 14z"/></svg>';
var BUBBLE = '<svg viewBox="0 0 24 24" width="14" height="14" aria-hidden="true"><path d="M21 6h-2v9H6v2c0 .55.45 1 1 1h11l4 4V7c0-.55-.45-1-1-1zm-4 6V3c0-.55-.45-1-1-1H3c-.55 0-1 .45-1 1v14l4-4h10c.55 0 1-.45 1-1z"/></svg>';

function link(over) {
  var s2 = Object.assign({}, state, over);
  var sp = new URLSearchParams();
  if (GAME) { sp.set("game", GAME.id); }
  if (s2.q) { sp.set("q", s2.q); }
  var qs = sp.toString();
  return "/news" + (qs ? "?" + qs : "");
}
function tabUrl() { return "/news" + (GAME ? "?" + hubQuery({}) : ""); }
function go(over) { window.location.href = link(over); }

function icon(svg, cls) {
  var sp = el("span", "ic" + (cls ? " " + cls : ""));
  sp.innerHTML = svg; /* static trusted markup, no user input */
  return sp;
}
function miniAvatar(name) {
  var av = el("div", "miniAv", name.charAt(0).toUpperCase());
  av.style.background = gradient(hueOf(name));
  return av;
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
/* Most popular first = most comments first (newest first on a tie). */
function byPopular(a, b) { return (b.replies - a.replies) || byDate(a, b); }
function matches(a) {
  var needle = state.q.toLowerCase();
  return !needle || (a.title + " " + a.body.join(" ")).toLowerCase().indexOf(needle) !== -1;
}
function section(title, node) {
  var box = el("section", "hubSection");
  var head = el("div", "sectionHead");
  head.appendChild(el("h2", "", title));
  box.appendChild(head);
  box.appendChild(node);
  return box;
}
function emptyNode() { return el("div", "emptyRow", "Nothing here yet."); }

/* --- cards --- */
function thumbBg(a) {
  return a.image ? "url('" + a.image + "') center / cover no-repeat" : gradient(a.hue);
}
/* --- tab views --- */
function clip(t, n) { return t.length > n ? t.slice(0, n - 1).trim() + "\u2026" : t; }

/* The one standard box used for every post in the feed (news, review or community post):
   optional image, title, text preview, author + date, comment count. */
function postCard(a) {
  var c = el("div", "fCard");
  var image = a.kind === "News" ? safeUpload(a.image) : a.image; /* news images live in uploads/news */
  if (image) {
    var img = el("a", "fThumb");
    img.href = detailUrl(a);
    img.style.background = "url('" + image + "') center / cover no-repeat";
    img.setAttribute("aria-label", a.title);
    c.appendChild(img);
  }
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
  return c;
}

/* Endless scroll: a 3-column grid of cards; 9 are shown first, then 6 more each time
   the sentinel below the grid comes near the viewport. */
function startFeed(content, items) {
  var feed = el("div", "feed");
  var sentinel = el("div", "feedSentinel");
  var status = el("div", "feedStatus");
  content.appendChild(feed);
  content.appendChild(sentinel);
  content.appendChild(status);
  var idx = 0, obs = null;

  function loadCards(n) {
    items.slice(idx, idx + n).forEach(function (a) { feed.appendChild(postCard(a)); });
    idx = Math.min(idx + n, items.length);
    status.textContent = idx < items.length ? "Loading more\u2026"
      : (items.length ? "You have reached the end. There is no more content to show." : "Nothing to show yet.");
  }

  loadCards(9);
  if (idx >= items.length) { return; }
  if (!("IntersectionObserver" in window)) { loadCards(items.length); return; }
  obs = new IntersectionObserver(function (entries) {
    if (!entries[entries.length - 1].isIntersecting) { return; }
    loadCards(6);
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
  stats.appendChild(el("span", "", ofKind("Community").length + " community posts"));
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
  txt.appendChild(price);
  body.appendChild(cap);
  body.appendChild(txt);
  banner.appendChild(body);
  content.appendChild(banner);

  /* Search box: searches the title and text of every post. */
  var bar = el("div", "dbar");
  bar.appendChild(searchForm("Search the community"));
  if (state.q) {
    var clear = el("a", "", "Clear search");
    clear.href = link({ q: "" });
    bar.appendChild(clear);
  }
  content.appendChild(bar);
  if (state.q) {
    var found = ITEMS.filter(matches).sort(byDate);
    content.appendChild(el("p", "popularNote", found.length + " result" + (found.length === 1 ? "" : "s") + " for \u201c" + state.q + "\u201d"));
    content.appendChild(el("hr", "blueRule"));
    startFeed(content, found);
    return;
  }

  /* 1. Latest news, in the same standard box */
  var latest = ofKind("News").slice(0, 3);
  var ng = el("div", "feed");
  latest.forEach(function (a) { ng.appendChild(postCard(a)); });
  if (!latest.length) { ng.appendChild(el("div", "emptyRow", "No announcements for " + GAME.name + " yet.")); }
  content.appendChild(section("Latest news", ng));

  /* 2. Most popular content, endless scroll */
  content.appendChild(el("p", "popularNote", "Most popular community and official content for " + GAME.name + " this week."));
  content.appendChild(el("hr", "blueRule"));
  var skip = latest.map(function (a) { return a.id; });
  startFeed(content, ITEMS.filter(function (i) { return skip.indexOf(i.id) === -1; }).sort(byPopular));
}

/* Shown at /news without a valid ?game=: pick the product whose hub you want. */
function renderChooser(content) {
  var msg = HUB.requested ? "That product could not be found. Pick one below."
    : "Pick a product to see its news, reviews and community posts.";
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

function render() {
  var content = document.getElementById("hubContent");
  content.textContent = "";
  showHubError(content);
  renderAll(content);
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
  state.q = (params.get("q") || "").trim().slice(0, 100);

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
    var li = el("li", "active");
    var a = el("a", "", x.l);
    a.href = tabUrl();
    li.appendChild(a);
    tabs.appendChild(li);
  });
  render();

  var top = el("button", "backTop", "Back to top");
  top.type = "button";
  top.addEventListener("click", function () { window.scrollTo({ top: 0, behavior: "smooth" }); });
  document.body.appendChild(top);
  window.addEventListener("scroll", function () { top.classList.toggle("show", window.scrollY > 600); });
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

  card.appendChild(el("p", "mutedText reviewHelp", it.helpful + " people found this review helpful"));

  var side = el("aside", "reviewSide");
  var av = el("div", "avatar", it.author.charAt(0).toUpperCase());
  av.style.background = gradient(hueOf(it.author));
  side.appendChild(av);
  side.appendChild(el("span", "name", it.author));
  var all = el("a", "", "Back to Community");
  all.href = tabUrl();
  side.appendChild(all);

  layout.appendChild(card);
  layout.appendChild(side);
  box.appendChild(layout);
}

/* ---------- Detail page (modeled on a Steam guide page) ---------- */
var MONTHS = ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"];
var comments = [], cmtPage = 1, CMT_SIZE = 5, postAuthor = "";

function fmtDate(d) {
  var p = d.split("-");
  return parseInt(p[2], 10) + " " + MONTHS[parseInt(p[1], 10) - 1];
}

function initHead(it) {
  document.getElementById("gameTitle").textContent = GAME.name;
  var tabs = document.getElementById("detailTabs");
  TABS.forEach(function (x) {
    var li = el("li", "active");
    var a = el("a", "", x.l);
    a.href = tabUrl();
    li.appendChild(a);
    tabs.appendChild(li);
  });
  var c = document.getElementById("crumbs");
  c.textContent = "";
  var g = el("a", "", GAME.name); g.href = tabUrl();
  var k = el("a", "", "Community"); k.href = tabUrl();
  c.appendChild(g);
  c.appendChild(document.createTextNode(" > "));
  c.appendChild(k);
  c.appendChild(document.createTextNode(" > " + (it.kind === "Review" ? it.author + "'s review" : it.title)));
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
  box.appendChild(head);

  var grid = el("div", "postGrid");
  var main = el("div", "postMain");
  var side = el("aside", "postSide");

  /* Community post: optional image and optional video link above the text. */
  if (it.kind === "Community" && it.image) {
    var hero = el("div", "hero");
    hero.style.background = thumbBg(it);
    hero.style.height = "320px";
    main.appendChild(hero);
  }
  if (it.kind === "Community" && it.video) {
    var vl = el("a", "", "Watch the video");
    vl.href = it.video;
    vl.target = "_blank";
    vl.rel = "noopener noreferrer";
    var vp = el("p", "mutedText");
    vp.appendChild(vl);
    main.appendChild(vp);
  }
  if (it.html && safeUpload(it.image)) {
    var cover = el("img", "articleCover");
    cover.src = safeUpload(it.image);
    cover.alt = it.title;
    cover.style.cssText = "width:100%;max-height:360px;object-fit:cover;border-radius:3px;margin-bottom:12px";
    main.appendChild(cover);
  }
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
    });
  } else {
    var wrap2 = el("section", "sec");
    it.body.forEach(function (t) { wrap2.appendChild(el("p", "", t)); });
    main.appendChild(wrap2);
  }
  main.appendChild(document.getElementById("comments"));

  var by = sideBox("Created by");
  var creator = el("div", "creator");
  var av = el("div", "cmtAvatar", it.author.charAt(0).toUpperCase());
  av.style.background = gradient(hueOf(it.author));
  creator.appendChild(av);
  creator.appendChild(el("div", "creatorName", it.author));
  by.appendChild(creator);
  side.appendChild(by);

  var det = sideBox("");
  det.appendChild(kv("Category:", it.kind === "News" ? (it.sale > 0 ? "Sale announcement" : "Announcement") : "Community"));
  det.appendChild(kv("Posted", fmtDate(it.date)));
  det.appendChild(kv("Updated", fmtDate(it.lastDate)));
  side.appendChild(det);

  var stats = sideBox("");
  stats.appendChild(kv("Comments", String(it.comments ? it.comments.length : 0), "sideCommentCount"));
  side.appendChild(stats);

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
  comments.push({ user: c.user, date: c.date, text: c.text });
  document.getElementById("sideCommentCount").textContent = comments.length;
  cmtPage = Math.ceil(comments.length / CMT_SIZE);
  renderComments();
}

/* Comment list + form. Article comments go to /news/comment and wait for admin approval;
   community-post comments go to /news/post-comment and appear at once.
   Store announcements and reviews have no comments in the database, so the section is hidden. */
function initComments(it) {
  if (!it.articleId && !it.postId) { document.getElementById("comments").hidden = true; return; }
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
    if (value.length < 3 || value.length > 500) { error.textContent = "Comment must be 3-500 characters."; return; }
    if (!HUB.viewer) { error.textContent = "Only signed-in members can comment."; return; }
    error.textContent = "";
    var body = new FormData();
    body.append(it.articleId ? "article_id" : "post_id", String(it.articleId || it.postId));
    body.append("content", value);
    body.append("csrf", HUB.csrf || "");
    button.disabled = true;
    fetch(it.articleId ? "/news/comment" : "/news/post-comment", { method: "POST", body: body, credentials: "same-origin" })
      .then(function (r) { return r.json().then(function (j) { return { ok: r.ok && j.ok, j: j }; }); })
      .then(function (res) {
        if (!res.ok) { error.textContent = res.j.message || "Could not send the comment."; return; }
        text.value = "";
        if (res.j.comment) { addComment(res.j.comment); } /* community post: shown at once */
        else { error.textContent = res.j.message || "Comment sent."; } /* article: waits for approval */
      })
      .catch(function () { error.textContent = "Could not reach the server."; })
      .then(function () { button.disabled = false; });
  });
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
    missLink.href = tabUrl();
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
