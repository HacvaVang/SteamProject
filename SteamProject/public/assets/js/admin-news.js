(() => {
  'use strict';

  /* ------------------------------------------------------------------
     Frontend-only: sample data lives in memory.
     Later, replace the helpers in the "DATA LAYER" block with PHP/MySQL
     calls (the editor <form> already posts to /admin/news).
  ------------------------------------------------------------------- */
  const CATEGORIES = ['Cập nhật', 'Sự kiện', 'Cộng đồng', 'Bảo trì', 'Hướng dẫn'];
  const PAGE_SIZE = 5;

  const art = (id, title, category, status, date, author, hue, excerpt, content, keywords, extra) => Object.assign({
    id, title, slug: slugify(title), category, status, date, author, hue, excerpt,
    content, keywords, metaTitle: '', metaDesc: '', image: ''
  }, extra || {});

  let articles = [
    art(1, 'Season 3: The Neon Siege is live', 'Cập nhật', 'published', '2026-11-18', 'Critical Strike Team', 200,
      'Season 3 adds ten new songs, a new boss gauntlet and a ranked co-op ladder.',
      '<p>Season 3 adds ten new songs, a new boss gauntlet and a ranked co-op ladder.</p><h2>What is new</h2><p>Every wave now scales to your squad\'s combined combo.</p>',
      ['season 3', 'update', 'co-op'], { metaDesc: 'Season 3 mang đến mười bài hát mới, boss mới và bảng xếp hạng co-op.' }),
    art(2, 'New class: the Sentinel joins the roster', 'Cập nhật', 'published', '2026-11-12', 'Critical Strike Team', 260,
      'The Sentinel is a shield-and-pulse support class built to protect teammates.',
      '<p>The Sentinel is a shield-and-pulse support class.</p><p>Perfect parries reflect projectiles and refill the squad rhythm meter.</p>',
      ['sentinel', 'class']),
    art(3, 'Community charts highlights', 'Cộng đồng', 'published', '2026-11-05', 'Community Team', 140,
      'The best player-made charts and song packs from the past month.',
      '<p>The best player-made charts and song packs from the past month.</p>', ['community', 'charts']),
    art(4, 'Scheduled maintenance on Tuesday', 'Bảo trì', 'published', '2026-10-29', 'Support Team', 30,
      'Servers will be offline for a short time while we deploy matchmaking.',
      '<p>Servers will be offline for about 30 minutes. Your progress and ranks are not affected.</p>', ['maintenance']),
    art(5, 'Improved audio sync for wireless headphones', 'Cập nhật', 'published', '2026-10-21', 'Critical Strike Team', 320,
      'A new latency calibration step helps wireless headphones stay on the beat.',
      '<p>Run the calibration from Settings, then Audio, after installing the update.</p>', ['audio', 'wireless']),
    art(6, 'Patch 1.4 notes: boss rebalance', 'Cập nhật', 'published', '2026-10-07', 'Critical Strike Team', 0,
      'Boss health and phase timings were retuned for squads of one to four players.',
      '<p>The Bass Titan second phase now telegraphs its attacks one beat earlier.</p>', ['patch', 'boss']),
    art(7, 'Gamepad support expanded', 'Hướng dẫn', 'published', '2026-09-30', 'Critical Strike Team', 230,
      'More controllers are now recognized out of the box.',
      '<p>Open Settings, then Controller, to remap dash, strike and parry.</p>', ['gamepad', 'controller']),
    art(8, 'Winter Sale: up to 70% off', 'Sự kiện', 'published', '2026-11-25', 'Store Team', 20,
      'Hundreds of games are discounted during the Winter Sale.',
      '<p>The Winter Sale runs for two weeks with daily deals.</p>', ['sale', 'winter']),
    art(9, 'Community tournament sign-ups open', 'Sự kiện', 'draft', '2026-12-01', 'Community Team', 170,
      'Register your squad for the first community tournament.',
      '<p>Registration opens next week. Details are still being finalised.</p>', ['tournament']),
    art(10, 'How to calibrate audio latency', 'Hướng dẫn', 'draft', '2026-12-03', 'Support Team', 290,
      'A step-by-step guide to fixing audio desync.',
      '<h2>Steps</h2><ul><li>Open Settings</li><li>Choose Audio</li></ul>', ['guide', 'audio']),
    art(11, 'Developer Q&A recap', 'Cộng đồng', 'published', '2026-09-18', 'Community Team', 100,
      'Answers to the most-voted questions from the last live Q&A.',
      '<p>Thanks to everyone who joined the stream.</p>', ['developer', 'qa']),
    art(12, 'Server migration complete', 'Bảo trì', 'published', '2026-09-10', 'Support Team', 50,
      'We have finished migrating to new data centres.',
      '<p>Latency should be lower for players across Southeast Asia.</p>', ['servers'])
  ];

  const cm = (id, articleId, user, text, date, status) => ({ id, articleId, user, text, date, status });
  let comments = [
    cm(1, 1, 'pixel_pete', 'Season 3 is amazing, the new boss gauntlet is brutal!', '2026-11-20 09:14', 'approved'),
    cm(2, 1, 'gabe_fan', 'Does the ranked ladder reset every season?', '2026-11-20 11:02', 'pending'),
    cm(3, 2, 'saigon_gamer', 'Sentinel is so fun with Blademaster.', '2026-11-15 18:40', 'approved'),
    cm(4, 3, 'modder99', 'Thanks for featuring my pack!', '2026-11-09 08:21', 'approved'),
    cm(5, 5, 'safe_user', 'Still have a bit of drift on Bluetooth. Any tips?', '2026-10-25 20:05', 'pending'),
    cm(6, 6, 'padmaster', 'The telegraph change makes phase two much fairer.', '2026-10-10 13:33', 'approved'),
    cm(7, 8, 'indie_lover', 'Great deals this year!', '2026-11-26 07:50', 'approved'),
    cm(8, 8, 'spam_bot_77', 'Buy cheap keys at http://example.com !!!', '2026-11-26 10:12', 'hidden'),
    cm(9, 4, 'safe_user', 'Will the maintenance affect ranked matches?', '2026-10-29 06:45', 'pending'),
    cm(10, 7, 'padmaster', 'Remapping works perfectly on my controller.', '2026-10-01 16:20', 'approved'),
    cm(11, 11, 'gabe_fan', 'Loved the Q&A, please do another one.', '2026-09-20 21:11', 'approved'),
    cm(12, 12, 'pixel_pete', 'Ping dropped from 80ms to 35ms for me.', '2026-09-12 12:00', 'approved'),
    cm(13, 2, 'modder99', 'Is the Sentinel getting a skin?', '2026-11-16 10:30', 'pending')
  ];
  let nextArticleId = 13;
  let nextCommentId = 14;

  /* ----------------------------- helpers ----------------------------- */
  const $ = (sel, root = document) => root.querySelector(sel);
  const $$ = (sel, root = document) => Array.from(root.querySelectorAll(sel));

  function esc(value) {
    return String(value ?? '').replace(/[&<>"']/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c]));
  }

  function normalize(value) {
    return String(value ?? '').toLocaleLowerCase()
      .normalize('NFD').replace(/[\u0300-\u036f]/g, '').replace(/đ/g, 'd')
      .replace(/[^a-z0-9]+/g, ' ').trim();
  }

  function slugify(value) {
    return normalize(value).replace(/\s+/g, '-').slice(0, 120);
  }

  function stripHtml(html) {
    const doc = new DOMParser().parseFromString(String(html || ''), 'text/html');
    return (doc.body.textContent || '').replace(/\s+/g, ' ').trim();
  }

  function formatDate(iso) {
    const m = /^(\d{4})-(\d{2})-(\d{2})/.exec(iso || '');
    return m ? `${m[3]}/${m[2]}/${m[1]}` : '';
  }

  const ALLOWED_TAGS = new Set(['P', 'BR', 'STRONG', 'B', 'EM', 'I', 'U', 'H2', 'H3', 'UL', 'OL', 'LI', 'BLOCKQUOTE', 'A', 'DIV']);
  function sanitizeHtml(html) {
    const doc = new DOMParser().parseFromString(`<div id="root">${html}</div>`, 'text/html');
    const walk = (node) => {
      Array.from(node.childNodes).forEach((child) => {
        if (child.nodeType === Node.COMMENT_NODE) { child.remove(); return; }
        if (child.nodeType !== Node.ELEMENT_NODE) return;
        if (['SCRIPT', 'STYLE', 'IFRAME', 'OBJECT', 'EMBED'].includes(child.tagName)) { child.remove(); return; }
        walk(child);
        if (!ALLOWED_TAGS.has(child.tagName)) {
          child.replaceWith(...Array.from(child.childNodes));
          return;
        }
        const href = child.tagName === 'A' ? child.getAttribute('href') : null;
        Array.from(child.attributes).forEach((attr) => child.removeAttribute(attr.name));
        if (href && /^(https?:|mailto:)/i.test(href.trim())) {
          child.setAttribute('href', href.trim());
          child.setAttribute('rel', 'noopener noreferrer');
          child.setAttribute('target', '_blank');
        } else if (child.tagName === 'A') {
          child.replaceWith(...Array.from(child.childNodes));
        }
      });
    };
    const root = doc.getElementById('root');
    walk(root);
    return root.innerHTML;
  }

  /* ------------------------------ DOM refs --------------------------- */
  const listView = $('#newsListView');
  if (!listView) return; // locked page (non-admin)

  const editor = $('#newsEditor');
  const notice = $('#newsNotice');
  const state = {
    tab: 'articles',
    article: { page: 1, q: '', status: '', category: '' },
    comment: { page: 1, q: '', status: '' }
  };
  let noticeTimer = null;
  let pendingImage = ''; // data URL of the chosen (not yet uploaded) thumbnail

  function flash(message) {
    notice.textContent = message;
    notice.hidden = false;
    clearTimeout(noticeTimer);
    noticeTimer = setTimeout(() => { notice.hidden = true; }, 4000);
  }

  const statusLabel = {
    published: 'Đã xuất bản', draft: 'Bản nháp',
    pending: 'Chờ duyệt', approved: 'Đã duyệt', hidden: 'Đã ẩn'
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
    $('#statTotal').textContent = articles.length;
    $('#statPublished').textContent = articles.filter((a) => a.status === 'published').length;
    $('#statDraft').textContent = articles.filter((a) => a.status === 'draft').length;
    $('#statPending').textContent = comments.filter((c) => c.status === 'pending').length;
    $('#tabArticlesCount').textContent = articles.length;
    $('#tabCommentsCount').textContent = comments.length;
  }

  /* ------------------------------ articles --------------------------- */
  function filteredArticles() {
    const f = state.article;
    const tokens = normalize(f.q).split(' ').filter(Boolean);
    return articles
      .filter((a) => (!f.status || a.status === f.status) && (!f.category || a.category === f.category))
      .filter((a) => {
        if (!tokens.length) return true;
        const hay = normalize([a.id, a.title, a.excerpt, stripHtml(a.content), a.keywords.join(' '), a.author, a.category].join(' '));
        return tokens.every((t) => hay.includes(t));
      })
      .sort((a, b) => (b.date || '').localeCompare(a.date || '') || b.id - a.id);
  }

  function renderArticles() {
    const list = filteredArticles();
    const start = (state.article.page - 1) * PAGE_SIZE;
    const body = $('#articleRows');
    const pageItems = list.slice(start, start + PAGE_SIZE);

    body.innerHTML = pageItems.map((a) => {
      const count = comments.filter((c) => c.articleId === a.id).length;
      const thumb = a.image
        ? `<img src="${esc(a.image)}" alt="" loading="lazy">`
        : `<span class="adminNewsThumbFallback" style="background:hsl(${Number(a.hue) || 220} 55% 45%)" aria-hidden="true">${esc(a.title.charAt(0).toUpperCase())}</span>`;
      const tags = a.keywords.slice(0, 3).map((k) => `<span>${esc(k)}</span>`).join('');
      return `<tr class="adminProductRow">
        <td><div class="adminProductIdentity">
          <span class="adminProductImage">${thumb}</span>
          <span class="adminProductInfo">
            <strong>${esc(a.title)}</strong>
            <small>#${a.id} · ${esc(a.author)}</small>
            <span class="adminProductSummary">${esc(a.excerpt)}</span>
            ${tags ? `<span class="adminProductTags">${tags}</span>` : ''}
          </span></div></td>
        <td>${esc(a.category)}</td>
        <td><span class="adminStatusPill is-${a.status}">${statusLabel[a.status]}</span></td>
        <td>${formatDate(a.date)}</td>
        <td><button type="button" class="adminButton adminButtonSmall adminButtonSecondary" data-view-comments="${a.id}">${count}</button></td>
        <td><div class="adminRowActions">
          <button type="button" class="adminButton adminButtonSmall adminButtonSecondary" data-edit="${a.id}">Sửa</button>
          <button type="button" class="adminButton adminButtonSmall adminButtonDanger" data-delete="${a.id}">Xóa</button>
        </div></td>
      </tr>`;
    }).join('');

    $('#articleEmpty').hidden = list.length > 0;
    renderPager($('#articlePager'), 'article', list.length, renderArticles);
  }

  /* ------------------------------ comments --------------------------- */
  function articleTitle(id) {
    const a = articles.find((x) => x.id === id);
    return a ? a.title : 'Bài viết đã xóa';
  }

  function filteredComments() {
    const f = state.comment;
    const tokens = normalize(f.q).split(' ').filter(Boolean);
    return comments
      .filter((c) => !f.status || c.status === f.status)
      .filter((c) => {
        if (!tokens.length) return true;
        return tokens.every((t) => normalize([c.user, c.text, articleTitle(c.articleId)].join(' ')).includes(t));
      })
      .sort((a, b) => b.date.localeCompare(a.date));
  }

  function renderComments() {
    const list = filteredComments();
    const start = (state.comment.page - 1) * PAGE_SIZE;
    $('#commentRows').innerHTML = list.slice(start, start + PAGE_SIZE).map((c) => {
      const approve = c.status !== 'approved'
        ? `<button type="button" class="adminButton adminButtonSmall adminButtonSecondary" data-cstatus="approved" data-id="${c.id}">Duyệt</button>` : '';
      const hide = c.status !== 'hidden'
        ? `<button type="button" class="adminButton adminButtonSmall adminButtonSecondary" data-cstatus="hidden" data-id="${c.id}">Ẩn</button>` : '';
      return `<tr class="adminProductRow">
        <td><div class="adminRecordIdentity"><strong>${esc(c.user)}</strong><small>${esc(c.date)}</small></div></td>
        <td><p class="adminCommentText">${esc(c.text)}</p></td>
        <td>${esc(articleTitle(c.articleId))}</td>
        <td><span class="adminStatusPill is-${c.status}">${statusLabel[c.status]}</span></td>
        <td><div class="adminRowActions">${approve}${hide}
          <button type="button" class="adminButton adminButtonSmall adminButtonDanger" data-cdelete="${c.id}">Xóa</button>
        </div></td>
      </tr>`;
    }).join('');
    $('#commentEmpty').hidden = list.length > 0;
    renderPager($('#commentPager'), 'comment', list.length, renderComments);
  }

  function renderAll() {
    renderStats();
    renderArticles();
    renderComments();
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
    $('#panelArticles').hidden = name !== 'articles';
    $('#panelComments').hidden = name !== 'comments';
  }

  $$('[data-news-tab]').forEach((tab) => {
    tab.addEventListener('click', () => switchTab(tab.dataset.newsTab));
    tab.addEventListener('keydown', (e) => {
      if (e.key === 'ArrowRight' || e.key === 'ArrowLeft') {
        switchTab(tab.dataset.newsTab === 'articles' ? 'comments' : 'articles', true);
      }
    });
  });

  /* ------------------------------ filters ---------------------------- */
  const categoryFilter = $('#articleCategoryFilter');
  categoryFilter.innerHTML = '<option value="">Tất cả danh mục</option>' + CATEGORIES.map((c) => `<option value="${esc(c)}">${esc(c)}</option>`).join('');
  $('#fCategory').innerHTML = '<option value="">— Chọn danh mục —</option>' + CATEGORIES.map((c) => `<option value="${esc(c)}">${esc(c)}</option>`).join('');

  function bindFilter(form, key, fields) {
    form.addEventListener('submit', (e) => e.preventDefault());
    Object.entries(fields).forEach(([prop, el]) => {
      el.addEventListener(prop === 'q' ? 'input' : 'change', () => {
        state[key][prop] = el.value;
        state[key].page = 1;
        key === 'article' ? renderArticles() : renderComments();
      });
    });
    if (fields.q) {
      fields.q.addEventListener('keydown', (e) => {
        if (e.key === 'Escape' && fields.q.value) { fields.q.value = ''; fields.q.dispatchEvent(new Event('input')); }
      });
    }
  }
  bindFilter($('#articleFilters'), 'article', { q: $('#articleSearch'), status: $('#articleStatusFilter'), category: categoryFilter });
  bindFilter($('#commentFilters'), 'comment', { q: $('#commentSearch'), status: $('#commentStatusFilter') });

  /* ---------------------- row actions (event delegation) ------------- */
  $('#articleRows').addEventListener('click', (e) => {
    const btn = e.target.closest('button');
    if (!btn) return;
    if (btn.dataset.edit) openEditor(Number(btn.dataset.edit));
    if (btn.dataset.delete) {
      const id = Number(btn.dataset.delete);
      if (confirm(`Xóa bài viết "${articleTitle(id)}"? Các bình luận của bài viết cũng sẽ bị xóa.`)) {
        articles = articles.filter((a) => a.id !== id);
        comments = comments.filter((c) => c.articleId !== id);
        renderAll();
        flash(`Đã xóa bài viết #${id}.`);
      }
    }
    if (btn.dataset.viewComments) {
      $('#commentSearch').value = articleTitle(Number(btn.dataset.viewComments));
      state.comment = { page: 1, q: $('#commentSearch').value, status: '' };
      $('#commentStatusFilter').value = '';
      renderComments();
      switchTab('comments');
    }
  });

  $('#commentRows').addEventListener('click', (e) => {
    const btn = e.target.closest('button');
    if (!btn) return;
    if (btn.dataset.cstatus) {
      const c = comments.find((x) => x.id === Number(btn.dataset.id));
      if (c) {
        c.status = btn.dataset.cstatus;
        renderAll();
        flash(c.status === 'approved' ? 'Đã duyệt bình luận.' : 'Đã ẩn bình luận.');
      }
    }
    if (btn.dataset.cdelete && confirm('Xóa bình luận này?')) {
      comments = comments.filter((c) => c.id !== Number(btn.dataset.cdelete));
      renderAll();
      flash('Đã xóa bình luận.');
    }
  });

  /* -------------------------------- editor --------------------------- */
  const f = {
    id: $('#fId'), title: $('#fTitle'), slug: $('#fSlug'), excerpt: $('#fExcerpt'),
    area: $('#fContentEditable'), content: $('#fContent'), status: $('#fStatus'),
    category: $('#fCategory'), date: $('#fDate'), image: $('#fImage'),
    metaTitle: $('#fMetaTitle'), metaDesc: $('#fMetaDesc'), keywords: $('#fKeywords')
  };
  let slugTouched = false;

  function setError(fieldId, message) {
    const out = $(`[data-error-for="${fieldId}"]`, editor);
    const input = document.getElementById(fieldId);
    if (out) { out.textContent = message || ''; out.classList.toggle('is-visible', Boolean(message)); }
    if (input) {
      if (message) input.setAttribute('aria-invalid', 'true'); else input.removeAttribute('aria-invalid');
      const box = input.closest('.adminWysiwyg');
      if (box) box.classList.toggle('is-invalid', Boolean(message));
    }
    if (fieldId === 'fImage') $('#dropzone').classList.toggle('is-invalid', Boolean(message));
  }

  function clearErrors() {
    $$('[data-error-for]', editor).forEach((el) => setError(el.dataset.errorFor, ''));
  }

  function updateCounters() {
    $('#excerptCount').textContent = f.excerpt.value.length;
    $('#metaTitleCount').textContent = f.metaTitle.value.length;
    $('#metaDescCount').textContent = f.metaDesc.value.length;
    $('#serpUrl').textContent = `/news/${f.slug.value || '…'}`;
    $('#serpTitle').textContent = f.metaTitle.value.trim() || f.title.value.trim() || 'Tiêu đề bài viết';
    $('#serpDesc').textContent = f.metaDesc.value.trim() || f.excerpt.value.trim() || 'Mô tả bài viết sẽ hiển thị ở đây.';
  }

  function setThumb(src) {
    pendingImage = src || '';
    const img = $('#thumbPreview');
    img.hidden = !src;
    if (src) img.src = src; else img.removeAttribute('src');
    $('#dropzoneText').hidden = Boolean(src);
    $('#removeThumb').hidden = !src;
  }

  function openEditor(id) {
    const a = id ? articles.find((x) => x.id === id) : null;
    clearErrors();
    editor.reset();
    f.id.value = a ? a.id : '';
    f.title.value = a ? a.title : '';
    f.slug.value = a ? a.slug : '';
    slugTouched = Boolean(a);
    f.excerpt.value = a ? a.excerpt : '';
    f.area.innerHTML = a ? a.content : '';
    f.status.value = a ? a.status : 'draft';
    f.category.value = a ? a.category : '';
    f.date.value = a ? a.date : new Date().toISOString().slice(0, 10);
    f.metaTitle.value = a ? a.metaTitle : '';
    f.metaDesc.value = a ? a.metaDesc : '';
    f.keywords.value = a ? a.keywords.join(', ') : '';
    setThumb(a ? a.image : '');
    $('#editorHeading').textContent = a ? `Chỉnh sửa bài viết #${a.id}` : 'Viết bài mới';
    updateCounters();
    listView.hidden = true;
    editor.hidden = false;
    f.title.focus();
    window.scrollTo({ top: 0, behavior: 'smooth' });
  }

  function closeEditor() {
    editor.hidden = true;
    listView.hidden = false;
  }

  $$('[data-news-new]').forEach((b) => b.addEventListener('click', () => openEditor(0)));
  $$('[data-news-cancel]').forEach((b) => b.addEventListener('click', closeEditor));

  f.title.addEventListener('input', () => {
    if (!slugTouched) f.slug.value = slugify(f.title.value);
    updateCounters();
  });
  f.slug.addEventListener('input', () => { slugTouched = true; updateCounters(); });
  [f.excerpt, f.metaTitle, f.metaDesc].forEach((el) => el.addEventListener('input', updateCounters));

  /* WYSIWYG toolbar */
  $$('.adminWysiwygBar button').forEach((btn) => {
    btn.addEventListener('mousedown', (e) => e.preventDefault()); // keep selection
    btn.addEventListener('click', () => {
      f.area.focus();
      const cmd = btn.dataset.cmd;
      if (cmd === 'createLink') {
        const url = prompt('Nhập địa chỉ liên kết (http:// hoặc https://):', 'https://');
        if (url && /^https?:\/\//i.test(url.trim())) document.execCommand('createLink', false, url.trim());
        else if (url) alert('Chỉ chấp nhận liên kết bắt đầu bằng http:// hoặc https://');
        return;
      }
      document.execCommand(cmd, false, btn.dataset.value ? `<${btn.dataset.value}>` : null);
    });
  });
  // Paste as plain text to avoid pulling in foreign markup/styles.
  f.area.addEventListener('paste', (e) => {
    e.preventDefault();
    const text = (e.clipboardData || window.clipboardData).getData('text/plain');
    document.execCommand('insertText', false, text);
  });

  /* Image: click or drag & drop, validated + previewed locally */
  const ALLOWED_IMG = ['image/jpeg', 'image/png', 'image/webp', 'image/gif'];
  const MAX_IMG = 2 * 1024 * 1024;
  const dropzone = $('#dropzone');

  function handleFile(file) {
    setError('fImage', '');
    if (!file) return;
    if (!ALLOWED_IMG.includes(file.type)) { setError('fImage', 'Chỉ chấp nhận ảnh JPG, PNG, WebP hoặc GIF.'); f.image.value = ''; return; }
    if (file.size > MAX_IMG) { setError('fImage', 'Ảnh vượt quá 2 MB.'); f.image.value = ''; return; }
    const reader = new FileReader();
    reader.onload = () => setThumb(String(reader.result));
    reader.readAsDataURL(file);
  }

  f.image.addEventListener('change', () => handleFile(f.image.files[0]));
  ['dragenter', 'dragover'].forEach((ev) => dropzone.addEventListener(ev, (e) => { e.preventDefault(); dropzone.classList.add('is-dragover'); }));
  ['dragleave', 'drop'].forEach((ev) => dropzone.addEventListener(ev, (e) => { e.preventDefault(); dropzone.classList.remove('is-dragover'); }));
  dropzone.addEventListener('drop', (e) => {
    const file = e.dataTransfer && e.dataTransfer.files[0];
    if (file) {
      try { const dt = new DataTransfer(); dt.items.add(file); f.image.files = dt.files; } catch (_) { /* older browsers */ }
      handleFile(file);
    }
  });
  $('#removeThumb').addEventListener('click', () => { f.image.value = ''; setThumb(''); setError('fImage', ''); });

  /* Validation + save */
  function validate() {
    clearErrors();
    const errors = {};
    const title = f.title.value.trim();
    const slug = f.slug.value.trim();
    const excerpt = f.excerpt.value.trim();
    const text = (f.area.textContent || '').replace(/\s+/g, ' ').trim();
    const keywords = f.keywords.value.split(',').map((k) => k.trim()).filter(Boolean);

    if (title.length < 5 || title.length > 150) errors.fTitle = 'Tiêu đề phải từ 5 đến 150 ký tự.';
    if (!/^[a-z0-9]+(?:-[a-z0-9]+)*$/.test(slug)) errors.fSlug = 'Slug chỉ gồm chữ thường, số và dấu gạch ngang.';
    else if (articles.some((a) => a.slug === slug && String(a.id) !== f.id.value)) errors.fSlug = 'Slug này đã được dùng cho bài viết khác.';
    if (excerpt.length < 10 || excerpt.length > 300) errors.fExcerpt = 'Tóm tắt phải từ 10 đến 300 ký tự.';
    if (text.length < 30) errors.fContentEditable = 'Nội dung phải có ít nhất 30 ký tự.';
    if (!CATEGORIES.includes(f.category.value)) errors.fCategory = 'Vui lòng chọn danh mục.';
    if (!/^\d{4}-\d{2}-\d{2}$/.test(f.date.value) || Number.isNaN(Date.parse(f.date.value))) errors.fDate = 'Ngày đăng không hợp lệ.';
    if (keywords.length > 10) errors.fKeywords = 'Tối đa 10 từ khóa.';
    else if (keywords.some((k) => k.length > 40)) errors.fKeywords = 'Mỗi từ khóa tối đa 40 ký tự.';

    Object.entries(errors).forEach(([id, msg]) => setError(id, msg));
    const firstId = Object.keys(errors)[0];
    if (firstId) document.getElementById(firstId).focus();
    return !firstId;
  }

  editor.addEventListener('submit', (e) => {
    e.preventDefault(); // frontend demo: save in memory. Remove to post to PHP.
    f.area.innerHTML = sanitizeHtml(f.area.innerHTML);
    f.content.value = f.area.innerHTML;
    if (!validate()) return;

    const isEdit = f.id.value !== '';
    const record = {
      id: isEdit ? Number(f.id.value) : nextArticleId++,
      title: f.title.value.trim(),
      slug: f.slug.value.trim(),
      category: f.category.value,
      status: f.status.value,
      date: f.date.value,
      excerpt: f.excerpt.value.trim(),
      content: f.content.value,
      keywords: Array.from(new Set(f.keywords.value.split(',').map((k) => k.trim()).filter(Boolean))),
      metaTitle: f.metaTitle.value.trim(),
      metaDesc: f.metaDesc.value.trim(),
      image: pendingImage
    };
    if (isEdit) {
      const idx = articles.findIndex((a) => a.id === record.id);
      articles[idx] = Object.assign({}, articles[idx], record);
    } else {
      articles.unshift(Object.assign({ author: 'Administrator', hue: Math.floor(Math.random() * 360) }, record));
      state.article.page = 1;
    }
    closeEditor();
    renderAll();
    flash(isEdit ? `Đã cập nhật bài viết #${record.id}.` : `Đã thêm bài viết mới #${record.id}.`);
  });

  /* ------------------------------- init ------------------------------ */
  renderAll();
  if (location.hash === '#comments') switchTab('comments');
})();
