<?php
require_once __DIR__ . '/../../../Helpers/product_data.php';
require_once __DIR__ . '/../../../Helpers/csrf.php';

$styles = [
    '/public/assets/css/admin-products.css',
    '/public/assets/css/admin-news.css',
];
$scripts = ['/public/assets/js/admin-news.js'];

$sessionUser = $currentUser ?? ($_SESSION['user'] ?? null);
$isAdmin = isAdminUser($sessionUser);
$adminPage = 'news';
$adminCrumb = ['Content'];
$adminHeading = 'Quản lý tin tức';
$adminBackLink = ['label' => 'Xem trang tin tức', 'href' => '/news'];
ob_start();
?>
<div class="flex flex-wrap items-center gap-2">
  <a href="/news" class="adminButton adminButtonSecondary">Xem trang tin tức</a>
  <?php if ($isAdmin): ?>
    <button type="button" class="adminButton adminButtonPrimary" data-post-new>+ Thêm bài đăng</button>
  <?php endif; ?>
</div>
<?php
$adminActionsHtml = ob_get_clean();
?>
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
      <input type="hidden" id="newsCsrf" value="<?= htmlspecialchars(csrf_token(), ENT_QUOTES, 'UTF-8') ?>">
      <div id="newsNotice" class="adminAlertSuccess" role="status" hidden></div>

      <section class="adminStats" aria-label="Thống kê bài đăng và bình luận">
        <article class="adminStatCard">
          <span class="adminStatIcon adminStatIconBlue" aria-hidden="true"><svg viewBox="0 0 24 24"><path d="M5 4h11v16H5zM16 8h3v10a2 2 0 0 1-2 2M8 8h5M8 12h5"/></svg></span>
          <div><span>Tổng bài đăng</span><strong id="statPosts">0</strong><small>Bài đăng cộng đồng</small></div>
        </article>
        <article class="adminStatCard">
          <span class="adminStatIcon adminStatIconGreen" aria-hidden="true"><svg viewBox="0 0 24 24"><circle cx="12" cy="12" r="8"/><path d="m8 12 2.5 2.5L16 9"/></svg></span>
          <div><span>Bài đăng đang hiển thị</span><strong id="statPostsPublished">0</strong><small>Hiển thị công khai</small></div>
        </article>
        <article class="adminStatCard">
          <span class="adminStatIcon adminStatIconOrange" aria-hidden="true"><svg viewBox="0 0 24 24"><path d="M4 20h4L19 9l-4-4L4 16zM13 7l4 4"/></svg></span>
          <div><span>Bài đăng chờ duyệt</span><strong id="statPostsPending">0</strong><small>Cần kiểm duyệt</small></div>
        </article>
        <article class="adminStatCard">
          <span class="adminStatIcon adminStatIconPurple" aria-hidden="true"><svg viewBox="0 0 24 24"><path d="M4 5h16v11H9l-5 4zM8 9h8M8 12h5"/></svg></span>
          <div><span>Bình luận chờ duyệt</span><strong id="statPending">0</strong><small>Cần kiểm duyệt</small></div>
        </article>
      </section>

      <!-- ===== Danh sách bài đăng cộng đồng + bình luận ===== -->
      <section class="adminCatalogPanel" id="newsListView" aria-label="Quản lý bài đăng và bình luận">
        <div class="adminProductPicker" id="productPicker">
          <div class="adminProductPickerRow">
            <label class="adminSearchBox">
              <svg viewBox="0 0 24 24" aria-hidden="true"><circle cx="10.8" cy="10.8" r="6.3"/><path d="m15.5 15.5 4.2 4.2"/></svg>
              <input type="search" id="productSearch" class="adminSearchInput" placeholder="Tìm sản phẩm để quản lý bài đăng và bình luận..." aria-label="Tìm sản phẩm" autocomplete="off">
            </label>
            <div class="adminSelectedProduct" id="selectedProduct" hidden>
              <span>Đang quản lý: <strong id="selectedProductName"></strong></span>
              <button type="button" class="adminButton adminButtonSmall adminButtonSecondary" id="clearProduct">Bỏ chọn</button>
            </div>
          </div>
          <div class="adminProductResults" id="productResults" role="list"></div>
        </div>
        <div class="adminCommerceTabs" role="tablist" aria-label="Nội dung quản lý">
          <button type="button" role="tab" id="tabPosts" class="adminNewsTab is-active" aria-selected="true" aria-controls="panelPosts" data-news-tab="posts">Bài đăng cộng đồng <span id="tabPostsCount">0</span></button>
          <button type="button" role="tab" id="tabComments" class="adminNewsTab" aria-selected="false" aria-controls="panelComments" data-news-tab="comments" tabindex="-1">Bình luận <span id="tabCommentsCount">0</span></button>
        </div>

        <div id="panelPosts" role="tabpanel" aria-labelledby="tabPosts">
          <div class="adminPanelHeader adminCatalogHeader">
            <div>
              <h2 class="adminFormHeading" id="postsHeading">Tất cả bài đăng cộng đồng</h2>
              <p>Thêm, sửa, ẩn, ghim hoặc xóa thảo luận, ảnh chụp màn hình, tranh, video và hướng dẫn trong hub của từng game.</p>
            </div>
            <button type="button" class="adminButton adminButtonPrimary" data-post-new>+ Thêm bài đăng</button>
          </div>
          <form class="adminSearchForm" role="search" id="postFilters" novalidate>
            <label class="adminSearchBox">
              <svg viewBox="0 0 24 24" aria-hidden="true"><circle cx="10.8" cy="10.8" r="6.3"/><path d="m15.5 15.5 4.2 4.2"/></svg>
              <input type="search" id="postSearch" class="adminSearchInput" placeholder="Tìm tiêu đề, nội dung, tác giả..." aria-label="Tìm kiếm bài đăng">
            </label>
            <select class="adminStatusFilter" id="postTypeFilter" aria-label="Lọc loại bài đăng">
              <option value="">Tất cả loại</option>
              <option value="Discussion">Thảo luận</option>
              <option value="Screenshot">Ảnh chụp màn hình</option>
              <option value="Artwork">Tranh</option>
              <option value="Video">Video</option>
              <option value="Guide">Hướng dẫn</option>
            </select>
            <select class="adminStatusFilter" id="postStatusFilter" aria-label="Lọc trạng thái bài đăng">
              <option value="">Tất cả trạng thái</option>
              <option value="published">Đang hiển thị</option>
              <option value="pending">Chờ duyệt</option>
              <option value="hidden">Đã ẩn</option>
              <option value="removed">Đã gỡ</option>
            </select>
          </form>
          <div class="adminTableWrap">
            <table class="adminTable adminNewsTable">
              <thead>
                <tr>
                  <th scope="col">Bài đăng</th>
                  <th scope="col">Game</th>
                  <th scope="col">Loại</th>
                  <th scope="col">Trạng thái</th>
                  <th scope="col">Bình luận</th>
                  <th scope="col"><span class="visuallyHidden">Thao tác</span></th>
                </tr>
              </thead>
              <tbody id="postRows"></tbody>
            </table>
          </div>
          <div class="adminEmptyState" id="postEmpty" hidden>Không có bài đăng phù hợp.</div>
          <nav class="adminPager" id="postPager" aria-label="Phân trang bài đăng"></nav>
        </div>

        <div id="panelComments" role="tabpanel" aria-labelledby="tabComments" hidden>
          <div class="adminPanelHeader adminCatalogHeader">
            <div>
              <h2 class="adminFormHeading" id="commentsHeading">Bình luận theo sản phẩm</h2>
              <p>Thêm, sửa, ẩn hoặc xóa bình luận của một sản phẩm, chủ yếu là bình luận trên bài đăng cộng đồng.</p>
            </div>
          </div>
          <div class="adminEmptyState" id="commentPickHint">Tìm và chọn một sản phẩm ở phía trên để xem toàn bộ bình luận của sản phẩm đó.</div>
          <div id="commentTools" hidden>
            <div class="adminCommentToolbar">
              <button type="button" class="adminButton adminButtonPrimary adminButtonSmall" data-comment-new>+ Thêm bình luận</button>
            </div>
            <form class="adminSearchForm" role="search" id="commentFilters" novalidate>
              <label class="adminSearchBox">
                <svg viewBox="0 0 24 24" aria-hidden="true"><circle cx="10.8" cy="10.8" r="6.3"/><path d="m15.5 15.5 4.2 4.2"/></svg>
                <input type="search" id="commentSearch" class="adminSearchInput" placeholder="Tìm người dùng, nội dung, bài viết..." aria-label="Tìm kiếm bình luận">
              </label>
              <select class="adminStatusFilter" id="commentSourceFilter" aria-label="Lọc nguồn bình luận">
                <option value="">Tất cả nguồn</option>
                <option value="article">Bài viết</option>
                <option value="post">Bài đăng cộng đồng</option>
              </select>
              <select class="adminStatusFilter" id="commentStatusFilter" aria-label="Lọc trạng thái bình luận">
                <option value="">Tất cả trạng thái</option>
                <option value="published">Đang hiển thị</option>
                <option value="pending">Chờ duyệt</option>
                <option value="hidden">Đã ẩn</option>
                <option value="removed">Đã gỡ</option>
              </select>
            </form>
            <div class="adminTableWrap">
              <table class="adminTable adminNewsTable">
                <thead>
                  <tr>
                    <th scope="col">Người dùng</th>
                    <th scope="col">Nội dung</th>
                    <th scope="col">Bài viết / bài đăng</th>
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
        </div>
      </section>

      <!-- ===== Trình soạn thảo bài đăng cộng đồng ===== -->
      <form class="adminNewsEditor" id="postEditor" novalidate hidden>
        <input type="hidden" id="pId" value="">
        <div class="adminPanelHeader adminNewsEditorHead">
          <div>
            <h2 class="adminFormHeading" id="postEditorHeading">Thêm bài đăng</h2>
            <p>Các trường có dấu * là bắt buộc. Bài đăng mới được đăng dưới tài khoản quản trị.</p>
          </div>
          <button type="button" class="adminButton adminButtonSecondary" data-editor-cancel>← Quay lại danh sách</button>
        </div>
        <div class="adminNewsEditorGrid">
          <div class="adminNewsMain">
            <div class="adminField">
              <label for="pTitle">Tiêu đề *</label>
              <input id="pTitle" type="text" maxlength="150" placeholder="5–150 ký tự" autocomplete="off">
              <p class="adminFieldError" data-error-for="pTitle" role="alert"></p>
            </div>
            <div class="adminField">
              <label for="pBody">Nội dung *</label>
              <textarea id="pBody" rows="12" maxlength="10000" placeholder="10–10.000 ký tự. Dòng bắt đầu bằng &quot;## &quot; là tiêu đề mục, dòng bắt đầu bằng &quot;- &quot; là gạch đầu dòng."></textarea>
              <p class="adminFieldError" data-error-for="pBody" role="alert"></p>
            </div>
            <div class="adminField" id="pVideoField" hidden>
              <label for="pVideo">Liên kết video (tùy chọn)</label>
              <input id="pVideo" type="url" maxlength="500" placeholder="https://...">
              <p class="adminFieldError" data-error-for="pVideo" role="alert"></p>
            </div>
          </div>
          <aside class="adminNewsSide" aria-label="Thiết lập bài đăng">
            <section class="adminSideCard">
              <h3>Thiết lập</h3>
              <div class="adminField">
                <label for="pGame">Game *</label>
                <select id="pGame" class="adminSelect"></select>
                <p class="adminFieldError" data-error-for="pGame" role="alert"></p>
              </div>
              <div class="adminField">
                <label for="pType">Loại bài đăng *</label>
                <select id="pType" class="adminSelect">
                  <option value="Discussion">Thảo luận</option>
                  <option value="Screenshot">Ảnh chụp màn hình</option>
                  <option value="Artwork">Tranh</option>
                  <option value="Video">Video</option>
                  <option value="Guide">Hướng dẫn</option>
                </select>
              </div>
              <div class="adminField" id="pSubField" hidden>
                <label for="pSub">Diễn đàn con</label>
                <select id="pSub" class="adminSelect"></select>
              </div>
              <div class="adminField" id="pCategoryField" hidden>
                <label for="pCategory">Danh mục hướng dẫn *</label>
                <select id="pCategory" class="adminSelect"></select>
                <p class="adminFieldError" data-error-for="pCategory" role="alert"></p>
              </div>
              <div class="adminField">
                <label for="pStatus">Trạng thái</label>
                <select id="pStatus" class="adminSelect">
                  <option value="published">Đang hiển thị</option>
                  <option value="pending">Chờ duyệt</option>
                  <option value="hidden">Đã ẩn</option>
                  <option value="removed">Đã gỡ</option>
                </select>
              </div>
              <label class="adminCheckRow"><input type="checkbox" id="pPinned"> Ghim bài đăng lên đầu</label>
            </section>
          </aside>
        </div>
        <div class="adminFormFooter">
          <span class="adminFormHint">Ảnh đính kèm của bài đăng do thành viên tải lên được giữ nguyên khi sửa.</span>
          <div class="adminRowActions">
            <button type="button" class="adminButton adminButtonSecondary" data-editor-cancel>Hủy</button>
            <button type="submit" class="adminButton adminButtonPrimary" id="postSaveBtn">Lưu bài đăng</button>
          </div>
        </div>
      </form>

      <!-- ===== Trình soạn thảo bình luận ===== -->
      <form class="adminNewsEditor" id="commentEditor" novalidate hidden>
        <input type="hidden" id="cId" value="">
        <input type="hidden" id="cSourceFixed" value="">
        <input type="hidden" id="cTargetFixed" value="">
        <div class="adminPanelHeader adminNewsEditorHead">
          <div>
            <h2 class="adminFormHeading" id="commentEditorHeading">Thêm bình luận</h2>
            <p id="commentEditorHint">Bình luận mới được đăng dưới tài khoản quản trị.</p>
          </div>
          <button type="button" class="adminButton adminButtonSecondary" data-editor-cancel>← Quay lại danh sách</button>
        </div>
        <div class="adminNewsMain adminCommentEditorBody">
          <div id="cTargetPicker">
            <div class="adminField">
              <label for="cSource">Bình luận cho *</label>
              <select id="cSource" class="adminSelect">
                <option value="post">Bài đăng cộng đồng</option>
                <option value="article">Bài viết</option>
              </select>
            </div>
            <div class="adminField">
              <label for="cTarget">Chọn bài *</label>
              <select id="cTarget" class="adminSelect"></select>
              <p class="adminFieldError" data-error-for="cTarget" role="alert"></p>
            </div>
          </div>
          <p class="adminCommentTargetInfo" id="cTargetInfo" hidden></p>
          <div class="adminField">
            <label for="cContent">Nội dung *</label>
            <textarea id="cContent" rows="5" maxlength="2000" placeholder="3–2000 ký tự"></textarea>
            <p class="adminFieldError" data-error-for="cContent" role="alert"></p>
          </div>
          <div class="adminField">
            <label for="cStatus">Trạng thái</label>
            <select id="cStatus" class="adminSelect">
              <option value="published">Đang hiển thị</option>
              <option value="pending">Chờ duyệt</option>
              <option value="hidden">Đã ẩn</option>
              <option value="removed">Đã gỡ</option>
            </select>
          </div>
        </div>
        <div class="adminFormFooter">
          <span class="adminFormHint">Khi sửa, người đăng ban đầu được giữ nguyên; chỉ nội dung và trạng thái thay đổi.</span>
          <div class="adminRowActions">
            <button type="button" class="adminButton adminButtonSecondary" data-editor-cancel>Hủy</button>
            <button type="submit" class="adminButton adminButtonPrimary" id="commentSaveBtn">Lưu bình luận</button>
          </div>
        </div>
      </form>
<?php endif; ?>
