(() => {
  'use strict';

  /* Community posts and comments are loaded and saved through the PHP/MariaDB API.
     Editorial articles are only kept (read-only) to label and target article comments. */
  let GAMES = [];
  const PAGE_SIZE = 5;
  // Same fixed lists the public hub and the server validate against.
  const GUIDE_CATS = ['Co-op', 'Multiplayer', 'Gameplay Basics', 'Modding Or Configuration', 'Secrets', 'Walkthroughs',
    'Game Modes', 'Achievements', 'Characters', 'Weapons', 'Workshop', 'Maps Or Levels',
    'Story Or Lore', 'Classes', 'Loot', 'Crafting', 'Trading'];
  const DISCUSSION_SUBS = ['General Discussions', 'Looking for Group', 'Help & Troubleshooting',
    'Feedback & Suggestions', 'Early Access Feedback'];
  let articles = [];
  let comments = [];
  let posts = [];
  let postComments = [];

  /* ----------------------------- helpers ----------------------------- */
  const $ = (sel, root = document) => root.querySelector(sel);
  const $$ = (sel, root = document) => Array.from(root.querySelectorAll(sel));

  async function api(url, options = {}) {
    // Every write carries the session CSRF token rendered into the page.
    const tokenField = document.getElementById('newsCsrf');
    if (options.body instanceof FormData && tokenField && !options.body.has('csrf')) {
      options.body.append('csrf', tokenField.value);
    }
    const response = await fetch(url, Object.assign({ credentials: 'same-origin' }, options));
    let payload;
    try { payload = await response.json(); } catch (_) { throw new Error('Máy chủ trả về phản hồi không hợp lệ.'); }
    if (!response.ok || !payload.ok) throw new Error(payload.message || 'Không thể hoàn tất thao tác.');
    return payload;
  }

  function populateDatabaseOptions() {
    $('#pGame').innerHTML = '<option value="">— Chọn game —</option>' + GAMES.map((game) =>
      `<option value="${Number(game.game_id)}">${esc(game.name)}</option>`).join('');
  }

  async function loadDatabaseData() {
    const data = await api('/admin/news/data');
    articles = data.articles || [];
    comments = data.comments || [];
    posts = data.posts || [];
    postComments = data.postComments || [];
    GAMES = data.games || [];
    populateDatabaseOptions();
    renderAll();
  }

  function esc(value) {
    return String(value ?? '').replace(/[&<>"']/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c]));
  }

  function normalize(value) {
    return String(value ?? '').toLocaleLowerCase()
      .normalize('NFD').replace(/[\u0300-\u036f]/g, '').replace(/đ/g, 'd')
      .replace(/[^a-z0-9]+/g, ' ').trim();
  }

  function formatDate(iso) {
    const m = /^(\d{4})-(\d{2})-(\d{2})/.exec(iso || '');
    return m ? `${m[3]}/${m[2]}/${m[1]}` : '';
  }

  /* ------------------------------ DOM refs --------------------------- */
  const listView = $('#newsListView');
  if (!listView) return; // locked page (non-admin)

  const postEditor = $('#postEditor');
  const commentEditor = $('#commentEditor');
  const editorForms = [postEditor, commentEditor];
  const notice = $('#newsNotice');
  const state = {
    tab: 'posts',
    comment: { page: 1, q: '', source: '', status: '' },
    post: { page: 1, q: '', type: '', status: '' },
    game: '', // selected product id ('' = none chosen)
    productQuery: ''
  };
  const inScope = (row) => !state.game || String(row.gameId) === state.game;
  let noticeTimer = null;

  function flash(message) {
    notice.textContent = message;
    notice.hidden = false;
    clearTimeout(noticeTimer);
    noticeTimer = setTimeout(() => { notice.hidden = true; }, 4000);
  }

  const statusLabel = {
    published: 'Đang hiển thị',
    pending: 'Chờ duyệt', approved: 'Đã duyệt', hidden: 'Đã ẩn', removed: 'Đã gỡ'
  };

  /* ------------------------------ pagination ------------------------- */
  function pageList(current, total) {
    const pages = new Set([1, total, current - 1, current, current + 1]);
    const sorted = Array.from(pages).filter((p) => p >= 1 && p <= total).sort((a, b) => a - b);
    const out = [];
    sorted.forEach((p, i) => {
      if (i > 0 && p - sorted[i - 1] > 1) out.push('…');
      out.push(p);
    });
    return out;
  }

  function renderPager(container, key, total, onChange) {
    const pages = Math.max(1, Math.ceil(total / PAGE_SIZE));
    const cur = state[key].page = Math.min(state[key].page, pages);
    container.hidden = total <= PAGE_SIZE;
    if (container.hidden) { container.innerHTML = ''; return; }
    const from = (cur - 1) * PAGE_SIZE + 1;
    const to = Math.min(total, cur * PAGE_SIZE);
    let html = `<span class="adminPagerInfo">Hiển thị ${from}–${to} / ${total}</span>`;
    html += `<button type="button" data-page="${cur - 1}" ${cur === 1 ? 'disabled' : ''} aria-label="Trang trước">‹</button>`;
    pageList(cur, pages).forEach((p) => {
      html += p === '…'
        ? '<span aria-hidden="true">…</span>'
        : `<button type="button" data-page="${p}" ${p === cur ? 'aria-current="page"' : ''} aria-label="Trang ${p}">${p}</button>`;
    });
    html += `<button type="button" data-page="${cur + 1}" ${cur === pages ? 'disabled' : ''} aria-label="Trang sau">›</button>`;
    container.innerHTML = html;
    $$('button[data-page]', container).forEach((btn) => {
      btn.addEventListener('click', () => {
        state[key].page = Number(btn.dataset.page);
        onChange();
      });
    });
  }

  /* ------------------------------ stats ------------------------------ */
  function renderStats() {
    const ps = posts.filter(inScope);
    const all = allComments().filter(inScope);
    $('#statPosts').textContent = ps.length;
    $('#statPostsPublished').textContent = ps.filter((p) => p.status === 'published').length;
    $('#statPostsPending').textContent = ps.filter((p) => p.status === 'pending').length;
    $('#statPending').textContent = all.filter((c) => c.status === 'pending').length;
    $('#tabPostsCount').textContent = ps.length;
    $('#tabCommentsCount').textContent = all.length;
  }

  /* Page of one article / post on the public site (what visitors actually see). */
  function publicUrl(gameId, itemId) {
    return `/news/detail?game=${encodeURIComponent(gameId)}&id=${encodeURIComponent(itemId)}`;
  }

  /* ------------------------------ comments --------------------------- */
  function articleTitle(id) {
    const a = articles.find((x) => x.id === id);
    return a ? a.title : 'Bài viết đã xóa';
  }

  /* Article comments and community-post comments merged into one list per product. */
  function allComments() {
    const fromArticles = comments.map((c) => ({
      key: 'a' + c.id, source: 'article', id: c.id, targetId: c.articleId, gameId: c.gameId, user: c.user, text: c.text,
      date: String(c.date || '').slice(0, 16), title: articleTitle(c.articleId),
      status: c.status === 'approved' ? 'published' : c.status
    }));
    const fromPosts = postComments.map((c) => ({
      key: 'p' + c.id, source: 'post', id: c.id, targetId: c.postId, gameId: c.gameId, user: c.user, text: c.text,
      date: String(c.date || '').slice(0, 16), title: c.postTitle, status: c.status
    }));
    return fromArticles.concat(fromPosts);
  }

  const commentStatusLabel = { published: 'Đang hiển thị', pending: 'Chờ duyệt', hidden: 'Đã ẩn', removed: 'Đã gỡ' };

  function filteredComments() {
    const f = state.comment;
    const tokens = normalize(f.q).split(' ').filter(Boolean);
    return allComments()
      .filter((c) => inScope(c) && (!f.source || c.source === f.source) && (!f.status || c.status === f.status))
      .filter((c) => !tokens.length || tokens.every((t) => normalize([c.user, c.text, c.title].join(' ')).includes(t)))
      .sort((a, b) => b.date.localeCompare(a.date) || b.id - a.id);
  }

  function renderComments() {
    const hasProduct = Boolean(state.game);
    $('#commentPickHint').hidden = hasProduct;
    $('#commentTools').hidden = !hasProduct;
    if (!hasProduct) return;
    const list = filteredComments();
    const start = (state.comment.page - 1) * PAGE_SIZE;
    $('#commentRows').innerHTML = list.slice(start, start + PAGE_SIZE).map((c) => {
      const show = c.status !== 'published'
        ? `<button type="button" class="adminButton adminButtonSmall adminButtonSecondary" data-csource="${c.source}" data-cstatus="published" data-id="${c.id}">Hiện</button>` : '';
      const hide = c.status !== 'hidden'
        ? `<button type="button" class="adminButton adminButtonSmall adminButtonSecondary" data-csource="${c.source}" data-cstatus="hidden" data-id="${c.id}">Ẩn</button>` : '';
      return `<tr class="adminProductRow">
        <td><div class="adminRecordIdentity"><strong>${esc(c.user)}</strong><small>${esc(c.date)}</small></div></td>
        <td><p class="adminCommentText">${esc(c.text)}</p></td>
        <td><span class="adminSourcePill">${c.source === 'article' ? 'Bài viết' : 'Cộng đồng'}</span><br>${esc(c.title)}</td>
        <td><span class="adminStatusPill is-${esc(c.status)}">${commentStatusLabel[c.status] || esc(c.status)}</span></td>
        <td><div class="adminRowActions">
          <button type="button" class="adminButton adminButtonSmall adminButtonSecondary" data-cedit="${c.key}">Sửa</button>${show}${hide}
          <button type="button" class="adminButton adminButtonSmall adminButtonDanger" data-csource="${c.source}" data-cdelete="${c.id}">Xóa</button>
        </div></td>
      </tr>`;
    }).join('');
    $('#commentEmpty').hidden = list.length > 0;
    renderPager($('#commentPager'), 'comment', list.length, renderComments);
  }

  /* --------------------------- community posts ----------------------- */
  const typeLabel = { Discussion: 'Thảo luận', Screenshot: 'Ảnh chụp', Artwork: 'Tranh', Video: 'Video', Guide: 'Hướng dẫn' };

  function filteredPosts() {
    const f = state.post;
    const tokens = normalize(f.q).split(' ').filter(Boolean);
    return posts
      .filter((p) => inScope(p) && (!f.type || p.type === f.type) && (!f.status || p.status === f.status))
      .filter((p) => !tokens.length || tokens.every((t) => normalize([p.id, p.title, p.excerpt, p.author, p.gameName, p.category].join(' ')).includes(t)))
      .sort((a, b) => b.date.localeCompare(a.date) || b.id - a.id);
  }

  function renderPosts() {
    const list = filteredPosts();
    const start = (state.post.page - 1) * PAGE_SIZE;
    $('#postRows').innerHTML = list.slice(start, start + PAGE_SIZE).map((p) => {
      const showBtn = p.status !== 'published'
        ? `<button type="button" class="adminButton adminButtonSmall adminButtonSecondary" data-pstatus="published" data-id="${p.id}">Hiện</button>` : '';
      const hideBtn = p.status === 'published'
        ? `<button type="button" class="adminButton adminButtonSmall adminButtonSecondary" data-pstatus="hidden" data-id="${p.id}">Ẩn</button>` : '';
      const pinBtn = `<button type="button" class="adminButton adminButtonSmall adminButtonSecondary" data-ppin="${p.pinned ? 'unpin' : 'pin'}" data-id="${p.id}">${p.pinned ? 'Bỏ ghim' : 'Ghim'}</button>`;
      return `<tr class="adminProductRow">
        <td><div class="adminProductInfo">
          <strong>${esc(p.title)}${p.pinned ? ' 📌' : ''}</strong>
          <small>#${p.id} · ${esc(p.author)} · ${formatDate(p.date)}${p.category ? ' · ' + esc(p.category) : ''}</small>
          <span class="adminProductSummary">${esc(p.excerpt)}</span>
        </div></td>
        <td>${esc(p.gameName)}</td>
        <td>${esc(typeLabel[p.type] || p.type)}</td>
        <td><span class="adminStatusPill is-${esc(p.status)}">${statusLabel[p.status] || esc(p.status)}</span></td>
        <td><button type="button" class="adminButton adminButtonSmall adminButtonSecondary" data-view-post-comments="${p.id}">${p.commentCount}</button></td>
        <td><div class="adminRowActions">
          ${p.status === 'published' ? `<a class="adminButton adminButtonSmall adminButtonSecondary" href="${publicUrl(p.gameId, 'p' + p.id)}" target="_blank" rel="noopener">Xem</a>` : ''}
          <button type="button" class="adminButton adminButtonSmall adminButtonSecondary" data-pedit="${p.id}">Sửa</button>${showBtn}${hideBtn}${pinBtn}
          <button type="button" class="adminButton adminButtonSmall adminButtonDanger" data-pdelete="${p.id}">Xóa</button>
        </div></td>
      </tr>`;
    }).join('');
    $('#postEmpty').hidden = list.length > 0;
    renderPager($('#postPager'), 'post', list.length, renderPosts);
  }

  function postTitle(id) {
    const p = posts.find((x) => x.id === id);
    return p ? p.title : 'Bài đăng đã xóa';
  }

  /* ------------------------- product picker -------------------------- */
  const selectedGame = () => GAMES.find((g) => String(g.game_id) === state.game) || null;

  function productCounts(g) {
    const id = String(g.game_id);
    const mine = (row) => String(row.gameId) === id;
    const cmts = allComments().filter(mine);
    return {
      posts: posts.filter(mine).length,
      comments: cmts.length,
      pending: cmts.filter((c) => c.status === 'pending').length
    };
  }

  function renderProductPicker() {
    const chosen = selectedGame();
    $('#selectedProduct').hidden = !chosen;
    if (chosen) $('#selectedProductName').textContent = chosen.name;
    const box = $('#productResults');
    const q = normalize(state.productQuery);
    if (chosen && !q) { box.hidden = true; box.innerHTML = ''; return; }
    const matches = GAMES.filter((g) => !q || normalize(g.name).includes(q));
    const shown = matches.slice(0, 12);
    box.hidden = false;
    if (!matches.length) { box.innerHTML = '<p class="adminProductResultsNote">Không tìm thấy sản phẩm nào.</p>'; return; }
    box.innerHTML = shown.map((g) => {
      const n = productCounts(g);
      const pending = n.pending ? ` · ${n.pending} chờ duyệt` : '';
      return `<button type="button" class="adminProductOption${String(g.game_id) === state.game ? ' is-active' : ''}" role="listitem" data-product="${Number(g.game_id)}">
        <strong>${esc(g.name)}</strong>
        <small>${n.posts} bài đăng · ${n.comments} bình luận${pending}</small>
      </button>`;
    }).join('') + (matches.length > shown.length
      ? `<p class="adminProductResultsNote">Hiển thị ${shown.length}/${matches.length} sản phẩm, hãy nhập thêm để thu hẹp.</p>` : '');
  }

  function renderHeadings() {
    const g = selectedGame();
    $('#postsHeading').textContent = g ? `Bài đăng cộng đồng của ${g.name}` : 'Tất cả bài đăng cộng đồng';
    $('#commentsHeading').textContent = g ? `Bình luận của ${g.name}` : 'Bình luận theo sản phẩm';
  }

  function selectProduct(id) {
    state.game = id;
    state.productQuery = '';
    $('#productSearch').value = '';
    ['comment', 'post'].forEach((k) => { state[k].page = 1; });
    renderAll();
  }

  function renderAll() {
    renderProductPicker();
    renderHeadings();
    renderStats();
    renderComments();
    renderPosts();
  }

  /* -------------------------------- tabs ----------------------------- */
  function switchTab(name, focus) {
    state.tab = name;
    $$('[data-news-tab]').forEach((tab) => {
      const on = tab.dataset.newsTab === name;
      tab.classList.toggle('is-active', on);
      tab.setAttribute('aria-selected', String(on));
      tab.tabIndex = on ? 0 : -1;
      if (on && focus) tab.focus();
    });
    $('#panelComments').hidden = name !== 'comments';
    $('#panelPosts').hidden = name !== 'posts';
  }

  $$('[data-news-tab]').forEach((tab) => {
    tab.addEventListener('click', () => switchTab(tab.dataset.newsTab));
    tab.addEventListener('keydown', (e) => {
      if (e.key === 'ArrowRight' || e.key === 'ArrowLeft') {
        const order = ['posts', 'comments'];
        const step = e.key === 'ArrowRight' ? 1 : -1;
        const next = order[(order.indexOf(tab.dataset.newsTab) + step + order.length) % order.length];
        switchTab(next, true);
      }
    });
  });

  /* ------------------------------ filters ---------------------------- */
  function bindFilter(form, key, fields) {
    form.addEventListener('submit', (e) => e.preventDefault());
    Object.entries(fields).forEach(([prop, el]) => {
      el.addEventListener(prop === 'q' ? 'input' : 'change', () => {
        state[key][prop] = el.value;
        state[key].page = 1;
        ({ comment: renderComments, post: renderPosts })[key]();
      });
    });
    if (fields.q) {
      fields.q.addEventListener('keydown', (e) => {
        if (e.key === 'Escape' && fields.q.value) { fields.q.value = ''; fields.q.dispatchEvent(new Event('input')); }
      });
    }
  }
  bindFilter($('#commentFilters'), 'comment', { q: $('#commentSearch'), source: $('#commentSourceFilter'), status: $('#commentStatusFilter') });
  bindFilter($('#postFilters'), 'post', { q: $('#postSearch'), type: $('#postTypeFilter'), status: $('#postStatusFilter') });

  /* Product picker: type to search products, click one to manage it. */
  const productSearch = $('#productSearch');
  productSearch.addEventListener('input', () => { state.productQuery = productSearch.value; renderProductPicker(); });
  productSearch.addEventListener('keydown', (e) => {
    if (e.key === 'Escape' && productSearch.value) { productSearch.value = ''; state.productQuery = ''; renderProductPicker(); }
    if (e.key === 'Enter') {
      e.preventDefault();
      const first = $('#productResults [data-product]');
      if (first) selectProduct(first.dataset.product);
    }
  });
  $('#productResults').addEventListener('click', (e) => {
    const btn = e.target.closest('[data-product]');
    if (btn) selectProduct(btn.dataset.product);
  });
  $('#clearProduct').addEventListener('click', () => selectProduct(''));

  /* ---------------- community post / comment actions ---------------- */
  function moderate(url, fields, doneMessage) {
    const body = new FormData();
    Object.entries(fields).forEach(([k, v]) => body.append(k, String(v)));
    return api(url, { method: 'POST', body })
      .then(async () => { await loadDatabaseData(); flash(doneMessage); })
      .catch((error) => flash(error.message));
  }

  $('#postRows').addEventListener('click', (e) => {
    const btn = e.target.closest('button');
    if (!btn) return;
    const id = Number(btn.dataset.id || btn.dataset.pdelete || btn.dataset.viewPostComments || btn.dataset.pedit);
    if (btn.dataset.pedit) { openPostEditor(id); return; }
    if (btn.dataset.pstatus) moderate('/admin/news/post', { id, action: btn.dataset.pstatus }, 'Đã cập nhật trạng thái bài đăng.');
    if (btn.dataset.ppin) moderate('/admin/news/post', { id, action: btn.dataset.ppin }, 'Đã cập nhật ghim bài đăng.');
    if (btn.dataset.pdelete && confirm(`Xóa bài đăng "${postTitle(id)}"? Các bình luận của bài đăng cũng sẽ bị xóa.`)) {
      moderate('/admin/news/post', { id, action: 'delete' }, `Đã xóa bài đăng #${id}.`);
    }
    if (btn.dataset.viewPostComments) {
      const post = posts.find((x) => x.id === id);
      if (post) openProductComments(String(post.gameId), post.title, 'post');
    }
  });

  function openProductComments(gameId, title, source) {
    selectProduct(gameId);
    state.comment = { page: 1, q: title, source, status: '' };
    $('#commentSearch').value = title;
    $('#commentSourceFilter').value = source;
    $('#commentStatusFilter').value = '';
    renderComments();
    switchTab('comments');
  }

  /* One handler for both comment kinds; the row says which endpoint owns it. */
  $('#commentRows').addEventListener('click', (e) => {
    const btn = e.target.closest('button');
    if (!btn) return;
    if (btn.dataset.cedit) {
      const row = allComments().find((x) => x.key === btn.dataset.cedit);
      if (row) openCommentEditor(row);
      return;
    }
    const url = btn.dataset.csource === 'article' ? '/admin/news/comment' : '/admin/news/post-comment';
    const id = Number(btn.dataset.id || btn.dataset.cdelete);
    if (btn.dataset.cstatus) {
      // Article comments call "visible" approved; community comments call it published.
      const action = btn.dataset.cstatus === 'published' && btn.dataset.csource === 'article' ? 'approved' : btn.dataset.cstatus;
      moderate(url, { id, action }, 'Đã cập nhật bình luận.');
    }
    if (btn.dataset.cdelete && confirm('Xóa bình luận này?')) {
      moderate(url, { id, action: 'delete' }, 'Đã xóa bình luận.');
    }
  });

  /* ------------------------ shared editor helpers -------------------- */
  function setError(fieldId, message, root) {
    const out = $(`[data-error-for="${fieldId}"]`, root);
    const input = document.getElementById(fieldId);
    if (out) { out.textContent = message || ''; out.classList.toggle('is-visible', Boolean(message)); }
    if (input) {
      if (message) input.setAttribute('aria-invalid', 'true'); else input.removeAttribute('aria-invalid');
    }
  }

  function clearErrors(root) {
    $$('[data-error-for]', root).forEach((el) => setError(el.dataset.errorFor, '', root));
  }

  /* Only one of the two editors (community post / comment) is open at a time. */
  function showEditor(form) {
    editorForms.forEach((x) => { x.hidden = x !== form; });
    listView.hidden = true;
    window.scrollTo({ top: 0, behavior: 'smooth' });
  }

  function closeEditor() {
    editorForms.forEach((x) => { x.hidden = true; });
    listView.hidden = false;
  }

  $$('[data-editor-cancel]').forEach((b) => b.addEventListener('click', closeEditor));

  /* ------------------------ community post editor -------------------- */
  const pf = {
    id: $('#pId'), title: $('#pTitle'), body: $('#pBody'), video: $('#pVideo'), game: $('#pGame'),
    type: $('#pType'), sub: $('#pSub'), category: $('#pCategory'), status: $('#pStatus'), pinned: $('#pPinned')
  };
  pf.sub.innerHTML = DISCUSSION_SUBS.map((name) => `<option value="${esc(name)}">${esc(name)}</option>`).join('');
  pf.category.innerHTML = '<option value="">— Chọn danh mục —</option>'
    + GUIDE_CATS.map((name) => `<option value="${esc(name)}">${esc(name)}</option>`).join('');

  // Discussions have a sub-forum, guides a category and videos a link; the server ignores the rest.
  function syncPostTypeFields() {
    const type = pf.type.value;
    $('#pSubField').hidden = type !== 'Discussion';
    $('#pCategoryField').hidden = type !== 'Guide';
    $('#pVideoField').hidden = type !== 'Video';
  }
  pf.type.addEventListener('change', syncPostTypeFields);

  function openPostEditor(id) {
    const post = id ? posts.find((x) => x.id === id) : null;
    clearErrors(postEditor);
    pf.id.value = post ? post.id : '';
    pf.title.value = post ? post.title : '';
    pf.body.value = post ? post.body : '';
    pf.video.value = post ? post.video : '';
    pf.game.value = post ? String(post.gameId) : (state.game || (GAMES[0] ? String(GAMES[0].game_id) : ''));
    pf.type.value = post ? post.type : 'Discussion';
    pf.sub.value = post && post.subCategory ? post.subCategory : DISCUSSION_SUBS[0];
    pf.category.value = post ? post.guideCategory : '';
    pf.status.value = post ? post.status : 'published';
    pf.pinned.checked = post ? Boolean(post.pinned) : false;
    $('#postEditorHeading').textContent = post ? `Chỉnh sửa bài đăng #${post.id}` : 'Thêm bài đăng';
    syncPostTypeFields();
    showEditor(postEditor);
    pf.title.focus();
  }

  function validatePost() {
    clearErrors(postEditor);
    const errors = {};
    const title = pf.title.value.trim();
    const body = pf.body.value.trim();
    const video = pf.video.value.trim();
    if (title.length < 5 || title.length > 150) errors.pTitle = 'Tiêu đề phải từ 5 đến 150 ký tự.';
    if (body.length < 10 || body.length > 10000) errors.pBody = 'Nội dung phải từ 10 đến 10.000 ký tự.';
    if (!pf.game.value || !GAMES.some((game) => String(game.game_id) === pf.game.value)) errors.pGame = 'Vui lòng chọn game.';
    if (pf.type.value === 'Guide' && !GUIDE_CATS.includes(pf.category.value)) errors.pCategory = 'Vui lòng chọn danh mục hướng dẫn.';
    if (pf.type.value === 'Video' && video && !/^https?:\/\//i.test(video)) errors.pVideo = 'Liên kết video phải bắt đầu bằng http:// hoặc https://.';
    Object.entries(errors).forEach(([fieldId, message]) => setError(fieldId, message, postEditor));
    const firstId = Object.keys(errors)[0];
    if (firstId) document.getElementById(firstId).focus();
    return !firstId;
  }

  postEditor.addEventListener('submit', async (e) => {
    e.preventDefault();
    if (!validatePost()) return;
    const isEdit = pf.id.value !== '';
    const body = new FormData();
    body.append('id', pf.id.value);
    body.append('game_id', pf.game.value);
    body.append('type', pf.type.value);
    body.append('title', pf.title.value.trim());
    body.append('body', pf.body.value.trim());
    body.append('sub', pf.sub.value);
    body.append('category', pf.category.value);
    body.append('video', pf.video.value.trim());
    body.append('status', pf.status.value);
    if (pf.pinned.checked) body.append('pinned', '1');
    const saveButton = $('#postSaveBtn');
    saveButton.disabled = true;
    try {
      const result = await api('/admin/news/post-save', { method: 'POST', body });
      await loadDatabaseData();
      closeEditor();
      switchTab('posts');
      flash(isEdit ? `Đã cập nhật bài đăng #${result.id}.` : `Đã thêm bài đăng mới #${result.id}.`);
    } catch (error) {
      flash(error.message);
    } finally {
      saveButton.disabled = false;
    }
  });

  $$('[data-post-new]').forEach((b) => b.addEventListener('click', () => openPostEditor(0)));

  /* --------------------------- comment editor ------------------------ */
  const cf = {
    id: $('#cId'), sourceFixed: $('#cSourceFixed'), source: $('#cSource'), target: $('#cTarget'),
    content: $('#cContent'), status: $('#cStatus')
  };

  // A new comment is attached to one article or post of the product being managed.
  function fillCommentTargets() {
    const rows = (cf.source.value === 'article' ? articles : posts).filter(inScope);
    cf.target.innerHTML = '<option value="">— Chọn —</option>' + rows.map((row) =>
      `<option value="${row.id}">#${row.id} · ${esc(row.title)}</option>`).join('');
  }
  cf.source.addEventListener('change', fillCommentTargets);

  function openCommentEditor(existing) {
    clearErrors(commentEditor);
    cf.id.value = existing ? existing.id : '';
    cf.sourceFixed.value = existing ? existing.source : '';
    cf.content.value = existing ? existing.text : '';
    cf.status.value = existing ? existing.status : 'published';
    const info = $('#cTargetInfo');
    $('#cTargetPicker').hidden = Boolean(existing);
    info.hidden = !existing;
    if (existing) {
      info.textContent = `${existing.source === 'article' ? 'Bài viết' : 'Bài đăng cộng đồng'}: ${existing.title} · Người bình luận: ${existing.user}`;
    } else {
      cf.source.value = 'post';
      fillCommentTargets();
    }
    $('#commentEditorHeading').textContent = existing ? `Chỉnh sửa bình luận #${existing.id}` : 'Thêm bình luận';
    $('#commentEditorHint').textContent = existing
      ? 'Chỉ nội dung và trạng thái có thể thay đổi.'
      : 'Bình luận mới được đăng dưới tài khoản quản trị.';
    showEditor(commentEditor);
    cf.content.focus();
  }

  commentEditor.addEventListener('submit', async (e) => {
    e.preventDefault();
    clearErrors(commentEditor);
    const isEdit = cf.id.value !== '';
    const content = cf.content.value.trim();
    const errors = {};
    if (content.length < 3 || content.length > 2000) errors.cContent = 'Bình luận phải từ 3 đến 2000 ký tự.';
    if (!isEdit && !cf.target.value) errors.cTarget = 'Vui lòng chọn bài viết hoặc bài đăng.';
    Object.entries(errors).forEach(([fieldId, message]) => setError(fieldId, message, commentEditor));
    const firstId = Object.keys(errors)[0];
    if (firstId) { document.getElementById(firstId).focus(); return; }

    const body = new FormData();
    body.append('id', cf.id.value);
    body.append('source', isEdit ? cf.sourceFixed.value : cf.source.value);
    if (!isEdit) body.append('target_id', cf.target.value);
    body.append('content', content);
    body.append('status', cf.status.value);
    const saveButton = $('#commentSaveBtn');
    saveButton.disabled = true;
    try {
      const result = await api('/admin/news/comment-save', { method: 'POST', body });
      await loadDatabaseData();
      closeEditor();
      switchTab('comments');
      flash(isEdit ? `Đã cập nhật bình luận #${result.id}.` : `Đã thêm bình luận mới #${result.id}.`);
    } catch (error) {
      flash(error.message);
    } finally {
      saveButton.disabled = false;
    }
  });

  $$('[data-comment-new]').forEach((b) => b.addEventListener('click', () => openCommentEditor(null)));

  /* ------------------------------- init ------------------------------ */
  switchTab(location.hash === '#comments' ? 'comments' : 'posts');
  loadDatabaseData().catch((error) => {
    flash(error.message + ' Kiểm tra MySQL/MariaDB và quyền Admin.');
    renderAll();
  });
})();
