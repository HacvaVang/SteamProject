<?php
require_once __DIR__ . '/../../../Helpers/product_data.php';

$styles = [
    '/public/assets/css/admin-products.css',
    '/public/assets/css/admin-news.css',
];
$scripts = ['/public/assets/js/admin-news.js'];

$sessionUser = $currentUser ?? ($_SESSION['user'] ?? null);
$isAdmin = isAdminUser($sessionUser);
?>
<section class="adminProductsWrap adminNewsWrap" aria-label="Quản lý tin tức">
  <aside class="adminSidebar" aria-label="Điều hướng quản trị">
    <a class="adminBrand" href="/admin/products">
      <span class="adminBrandMark" aria-hidden="true">S</span>
      <span class="adminBrandText"><strong>Steam</strong><small>ADMIN PANEL</small></span>
    </a>
    <p class="adminNavLabel">MENU</p>
    <nav class="adminSidebarNav">
      <a class="adminNavLink" href="/admin/products">
        <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M4 4h7v7H4zM14 4h6v4h-6zM14 11h6v9h-6zM4 14h7v6H4z"/></svg>
        <span>Sản phẩm</span>
      </a>
      <a class="adminNavLink is-active" href="/admin/news" aria-current="page">
        <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M5 4h11v16H5zM16 8h3v10a2 2 0 0 1-2 2M8 8h5M8 12h5M8 16h3"/></svg>
        <span>Tin tức</span>
      </a>
      <a class="adminNavLink" href="/admin/qa">
        <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M4 5h16v11H9l-5 4zM8 9h8M8 12h5"/></svg>
        <span>Q&amp;A</span>
      </a>
      <a class="adminNavLink" href="/admin/orders">
        <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M4 5h16v15H4zM8 9h8M8 13h8M8 17h4"/></svg>
        <span>Giỏ hàng &amp; đơn hàng</span>
      </a>
      <a class="adminNavLink" href="/admin/faqs">
        <svg viewBox="0 0 24 24" aria-hidden="true"><circle cx="12" cy="12" r="8"/><path d="M9.8 9a2.3 2.3 0 1 1 3.8 1.7c-1 .8-1.6 1.2-1.6 2.8M12 17h.01"/></svg>
        <span>FAQ</span>
      </a>
    </nav>
    <div class="adminSidebarBottom">
      <a class="adminNavLink" href="/news">
        <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M3 11 12 4l9 7M5 10v10h14V10M9 20v-6h6v6"/></svg>
        <span>Xem trang tin tức</span>
      </a>
      <div class="adminSidebarUser">
        <span class="adminAvatar" aria-hidden="true">A</span>
        <span><strong><?= $isAdmin ? 'Administrator' : 'Guest' ?></strong><small><?= $isAdmin ? 'Quản trị viên' : 'Chưa có quyền Admin' ?></small></span>
      </div>
    </div>
  </aside>

  <div class="adminDashboardMain">
    <header class="adminTopbar">
      <div>
        <p class="adminBreadcrumb">Admin <span>/</span> Content</p>
        <h1>Quản lý tin tức</h1>
      </div>
      <div class="adminTopbarActions">
        <a href="/news" class="adminButton adminButtonSecondary">Xem trang tin tức</a>
        <?php if ($isAdmin): ?>
          <button type="button" class="adminButton adminButtonPrimary" data-news-new>+ Viết bài mới</button>
        <?php endif; ?>
      </div>
    </header>

    <div class="adminDashboardContent">
<?php if (!$isAdmin): ?>
      <section class="adminLockedBox" aria-label="Yêu cầu quyền Admin">
        <span class="adminLockIcon" aria-hidden="true">!</span>
        <div>
          <h2>Truy cập bị hạn chế</h2>
          <p>Trang quản lý tin tức chỉ dành cho tài khoản có quyền Admin.</p>
          <div class="adminLockedActions">
            <a href="/login" class="adminButton adminButtonPrimary">Đăng nhập tài khoản Admin</a>
            <a href="/news" class="adminButton adminButtonSecondary">Quay lại trang tin tức</a>
          </div>
        </div>
      </section>
<?php else: ?>
      <div id="newsNotice" class="adminAlertSuccess" role="status" hidden></div>

      <section class="adminStats" aria-label="Thống kê tin tức">
        <article class="adminStatCard">
          <span class="adminStatIcon adminStatIconBlue" aria-hidden="true"><svg viewBox="0 0 24 24"><path d="M5 4h11v16H5zM16 8h3v10a2 2 0 0 1-2 2M8 8h5M8 12h5"/></svg></span>
          <div><span>Tổng bài viết</span><strong id="statTotal">0</strong><small>Tất cả trạng thái</small></div>
        </article>
        <article class="adminStatCard">
          <span class="adminStatIcon adminStatIconGreen" aria-hidden="true"><svg viewBox="0 0 24 24"><circle cx="12" cy="12" r="8"/><path d="m8 12 2.5 2.5L16 9"/></svg></span>
          <div><span>Đã xuất bản</span><strong id="statPublished">0</strong><small>Hiển thị công khai</small></div>
        </article>
        <article class="adminStatCard">
          <span class="adminStatIcon adminStatIconOrange" aria-hidden="true"><svg viewBox="0 0 24 24"><path d="M4 20h4L19 9l-4-4L4 16zM13 7l4 4"/></svg></span>
          <div><span>Bản nháp</span><strong id="statDraft">0</strong><small>Chưa xuất bản</small></div>
        </article>
        <article class="adminStatCard">
          <span class="adminStatIcon adminStatIconPurple" aria-hidden="true"><svg viewBox="0 0 24 24"><path d="M4 5h16v11H9l-5 4zM8 9h8M8 12h5"/></svg></span>
          <div><span>Bình luận chờ duyệt</span><strong id="statPending">0</strong><small>Cần kiểm duyệt</small></div>
        </article>
      </section>

      <!-- ===== Danh sách bài viết + bình luận ===== -->
      <section class="adminCatalogPanel" id="newsListView" aria-label="Danh sách tin tức">
        <div class="adminCommerceTabs" role="tablist" aria-label="Nội dung quản lý">
          <button type="button" role="tab" id="tabArticles" class="adminNewsTab is-active" aria-selected="true" aria-controls="panelArticles" data-news-tab="articles">Bài viết <span id="tabArticlesCount">0</span></button>
          <button type="button" role="tab" id="tabComments" class="adminNewsTab" aria-selected="false" aria-controls="panelComments" data-news-tab="comments" tabindex="-1">Bình luận <span id="tabCommentsCount">0</span></button>
        </div>

        <div id="panelArticles" role="tabpanel" aria-labelledby="tabArticles">
          <div class="adminPanelHeader adminCatalogHeader">
            <div>
              <h2 class="adminFormHeading">Danh sách bài viết</h2>
              <p>Tìm kiếm, thêm, sửa, xóa bài viết và quản lý SEO.</p>
            </div>
          </div>
          <form class="adminSearchForm" role="search" id="articleFilters" novalidate>
            <label class="adminSearchBox">
              <svg viewBox="0 0 24 24" aria-hidden="true"><circle cx="10.8" cy="10.8" r="6.3"/><path d="m15.5 15.5 4.2 4.2"/></svg>
              <input type="search" id="articleSearch" class="adminSearchInput" placeholder="Tìm tiêu đề, nội dung, từ khóa, tác giả..." aria-label="Tìm kiếm bài viết">
            </label>
            <select class="adminStatusFilter" id="articleStatusFilter" aria-label="Lọc trạng thái bài viết">
              <option value="">Tất cả trạng thái</option>
              <option value="published">Đã xuất bản</option>
              <option value="draft">Bản nháp</option>
            </select>
            <select class="adminStatusFilter" id="articleCategoryFilter" aria-label="Lọc danh mục"></select>
          </form>
          <div class="adminTableWrap">
            <table class="adminTable adminNewsTable">
              <thead>
                <tr>
                  <th scope="col">Bài viết</th>
                  <th scope="col">Danh mục</th>
                  <th scope="col">Trạng thái</th>
                  <th scope="col">Ngày đăng</th>
                  <th scope="col">Bình luận</th>
                  <th scope="col"><span class="visuallyHidden">Thao tác</span></th>
                </tr>
              </thead>
              <tbody id="articleRows"></tbody>
            </table>
          </div>
          <div class="adminEmptyState" id="articleEmpty" hidden>Không tìm thấy bài viết nào.</div>
          <nav class="adminPager" id="articlePager" aria-label="Phân trang bài viết"></nav>
        </div>

        <div id="panelComments" role="tabpanel" aria-labelledby="tabComments" hidden>
          <div class="adminPanelHeader adminCatalogHeader">
            <div>
              <h2 class="adminFormHeading">Bình luận của người dùng</h2>
              <p>Duyệt, ẩn hoặc xóa bình luận trên các bài viết.</p>
            </div>
          </div>
          <form class="adminSearchForm" role="search" id="commentFilters" novalidate>
            <label class="adminSearchBox">
              <svg viewBox="0 0 24 24" aria-hidden="true"><circle cx="10.8" cy="10.8" r="6.3"/><path d="m15.5 15.5 4.2 4.2"/></svg>
              <input type="search" id="commentSearch" class="adminSearchInput" placeholder="Tìm người dùng, nội dung, bài viết..." aria-label="Tìm kiếm bình luận">
            </label>
            <select class="adminStatusFilter" id="commentStatusFilter" aria-label="Lọc trạng thái bình luận">
              <option value="">Tất cả trạng thái</option>
              <option value="pending">Chờ duyệt</option>
              <option value="approved">Đã duyệt</option>
              <option value="hidden">Đã ẩn</option>
            </select>
          </form>
          <div class="adminTableWrap">
            <table class="adminTable adminNewsTable">
              <thead>
                <tr>
                  <th scope="col">Người dùng</th>
                  <th scope="col">Nội dung</th>
                  <th scope="col">Bài viết</th>
                  <th scope="col">Trạng thái</th>
                  <th scope="col"><span class="visuallyHidden">Thao tác</span></th>
                </tr>
              </thead>
              <tbody id="commentRows"></tbody>
            </table>
          </div>
          <div class="adminEmptyState" id="commentEmpty" hidden>Không có bình luận phù hợp.</div>
          <nav class="adminPager" id="commentPager" aria-label="Phân trang bình luận"></nav>
        </div>
      </section>

      <!-- ===== Trình soạn thảo bài viết ===== -->
      <form class="adminNewsEditor" id="newsEditor" method="POST" action="/admin/news" enctype="multipart/form-data" novalidate hidden>
        <input type="hidden" name="admin_action" value="save">
        <input type="hidden" name="id" id="fId" value="">
        <div class="adminPanelHeader adminNewsEditorHead">
          <div>
            <h2 class="adminFormHeading" id="editorHeading">Viết bài mới</h2>
            <p>Các trường có dấu * là bắt buộc.</p>
          </div>
          <button type="button" class="adminButton adminButtonSecondary" data-news-cancel>← Quay lại danh sách</button>
        </div>

        <div class="adminNewsEditorGrid">
          <div class="adminNewsMain">
            <div class="adminField">
              <label for="fTitle">Tiêu đề bài viết *</label>
              <input id="fTitle" type="text" name="title" maxlength="150" placeholder="5–150 ký tự" autocomplete="off">
              <p class="adminFieldError" data-error-for="fTitle" role="alert"></p>
            </div>
            <div class="adminField">
              <label for="fSlug">Đường dẫn (slug) *</label>
              <input id="fSlug" type="text" name="slug" maxlength="120" placeholder="tu-dong-tao-tu-tieu-de" autocomplete="off">
              <p class="adminFieldError" data-error-for="fSlug" role="alert"></p>
            </div>
            <div class="adminField">
              <label for="fExcerpt">Tóm tắt *</label>
              <textarea id="fExcerpt" name="excerpt" rows="3" maxlength="300" placeholder="10–300 ký tự"></textarea>
              <p class="adminFieldHelp"><span id="excerptCount">0</span>/300</p>
              <p class="adminFieldError" data-error-for="fExcerpt" role="alert"></p>
            </div>
            <div class="adminField">
              <span class="adminFieldLabel" id="contentLabel">Nội dung *</span>
              <div class="adminWysiwyg">
                <div class="adminWysiwygBar" role="toolbar" aria-label="Định dạng văn bản" aria-controls="fContentEditable">
                  <button type="button" data-cmd="bold" title="In đậm" aria-label="In đậm"><strong>B</strong></button>
                  <button type="button" data-cmd="italic" title="In nghiêng" aria-label="In nghiêng"><em>I</em></button>
                  <button type="button" data-cmd="underline" title="Gạch chân" aria-label="Gạch chân"><u>U</u></button>
                  <span class="adminWysiwygSep" aria-hidden="true"></span>
                  <button type="button" data-cmd="formatBlock" data-value="h2" title="Tiêu đề lớn" aria-label="Tiêu đề lớn">H2</button>
                  <button type="button" data-cmd="formatBlock" data-value="h3" title="Tiêu đề nhỏ" aria-label="Tiêu đề nhỏ">H3</button>
                  <button type="button" data-cmd="formatBlock" data-value="p" title="Đoạn văn" aria-label="Đoạn văn">¶</button>
                  <span class="adminWysiwygSep" aria-hidden="true"></span>
                  <button type="button" data-cmd="insertUnorderedList" title="Danh sách chấm" aria-label="Danh sách chấm">• List</button>
                  <button type="button" data-cmd="insertOrderedList" title="Danh sách số" aria-label="Danh sách số">1. List</button>
                  <button type="button" data-cmd="formatBlock" data-value="blockquote" title="Trích dẫn" aria-label="Trích dẫn">“ ”</button>
                  <span class="adminWysiwygSep" aria-hidden="true"></span>
                  <button type="button" data-cmd="createLink" title="Chèn liên kết" aria-label="Chèn liên kết">Link</button>
                  <button type="button" data-cmd="removeFormat" title="Xóa định dạng" aria-label="Xóa định dạng">Tx</button>
                  <button type="button" data-cmd="undo" title="Hoàn tác" aria-label="Hoàn tác">↶</button>
                  <button type="button" data-cmd="redo" title="Làm lại" aria-label="Làm lại">↷</button>
                </div>
                <div id="fContentEditable" class="adminWysiwygArea" contenteditable="true" role="textbox" aria-multiline="true" aria-labelledby="contentLabel" spellcheck="true"></div>
              </div>
              <input type="hidden" name="content" id="fContent" value="">
              <p class="adminFieldError" data-error-for="fContentEditable" role="alert"></p>
            </div>
          </div>

          <aside class="adminNewsSide" aria-label="Thiết lập bài viết">
            <section class="adminSideCard">
              <h3>Xuất bản</h3>
              <div class="adminField">
                <label for="fStatus">Trạng thái</label>
                <select id="fStatus" name="status" class="adminSelect">
                  <option value="draft">Bản nháp</option>
                  <option value="published">Xuất bản</option>
                </select>
              </div>
              <div class="adminField">
                <label for="fCategory">Danh mục *</label>
                <select id="fCategory" name="category" class="adminSelect"></select>
                <p class="adminFieldError" data-error-for="fCategory" role="alert"></p>
              </div>
              <div class="adminField">
                <label for="fDate">Ngày đăng</label>
                <input id="fDate" type="date" name="published_at">
                <p class="adminFieldError" data-error-for="fDate" role="alert"></p>
              </div>
            </section>

            <section class="adminSideCard">
              <h3>Ảnh đại diện</h3>
              <div class="adminDropzone" id="dropzone">
                <img id="thumbPreview" alt="Xem trước ảnh đại diện" hidden>
                <div class="adminDropzoneText" id="dropzoneText">
                  <strong>Kéo &amp; thả ảnh vào đây</strong>
                  <span>hoặc bấm để chọn (JPG, PNG, WebP, GIF · tối đa 2 MB)</span>
                </div>
                <input id="fImage" type="file" name="thumbnail" accept="image/png,image/jpeg,image/webp,image/gif" aria-label="Chọn ảnh đại diện">
              </div>
              <button type="button" class="adminButton adminButtonSmall adminButtonSecondary adminRemoveThumb" id="removeThumb" hidden>Gỡ ảnh</button>
              <p class="adminFieldError" data-error-for="fImage" role="alert"></p>
            </section>

            <section class="adminSideCard">
              <h3>SEO</h3>
              <div class="adminField">
                <label for="fMetaTitle">Tiêu đề SEO</label>
                <input id="fMetaTitle" type="text" name="meta_title" maxlength="70" placeholder="Mặc định lấy từ tiêu đề">
                <p class="adminFieldHelp"><span id="metaTitleCount">0</span>/70</p>
              </div>
              <div class="adminField">
                <label for="fMetaDesc">Mô tả SEO</label>
                <textarea id="fMetaDesc" name="meta_description" rows="3" maxlength="160" placeholder="Tối đa 160 ký tự"></textarea>
                <p class="adminFieldHelp"><span id="metaDescCount">0</span>/160</p>
              </div>
              <div class="adminField">
                <label for="fKeywords">Từ khóa (phân cách bằng dấu phẩy)</label>
                <input id="fKeywords" type="text" name="keywords" placeholder="steam, update, patch">
                <p class="adminFieldError" data-error-for="fKeywords" role="alert"></p>
              </div>
              <div class="adminSerp" aria-label="Xem trước kết quả tìm kiếm">
                <span class="adminSerpUrl" id="serpUrl">/news/…</span>
                <span class="adminSerpTitle" id="serpTitle">Tiêu đề bài viết</span>
                <span class="adminSerpDesc" id="serpDesc">Mô tả bài viết sẽ hiển thị ở đây.</span>
              </div>
            </section>
          </aside>
        </div>

        <div class="adminFormFooter">
          <span class="adminFormHint">Dữ liệu được kiểm tra ở phía trình duyệt; phía server (PHP) cần kiểm tra lại khi lưu.</span>
          <div class="adminRowActions">
            <button type="button" class="adminButton adminButtonSecondary" data-news-cancel>Hủy</button>
            <button type="submit" class="adminButton adminButtonPrimary" id="saveBtn">Lưu bài viết</button>
          </div>
        </div>
      </form>
<?php endif; ?>
    </div>
  </div>
</section>
