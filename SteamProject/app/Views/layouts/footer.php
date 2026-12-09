<?php
require_once __DIR__ . '/../../Helpers/settings_data.php';
$footerSettings = getSettings();
?>
<footer class="site-footer">
  <div class="footer-container">
    <div class="footer-brand">
      <a href="/" aria-label="Về trang chủ"><img src="<?= e($footerSettings['logo']) ?>" alt="<?= e($footerSettings['site_name']) ?>" class="footer-logo"></a>
      <p><?= e($footerSettings['intro']) ?></p>
    </div>
    <nav class="footer-navigation" aria-label="Liên kết nhanh"><h3>Khám phá</h3><ul>
      <li><a href="/">Trang chủ</a></li><li><a href="/products">Cửa hàng</a></li>
      <li><a href="/about">Giới thiệu</a></li><li><a href="/news">Tin tức</a></li>
    </ul></nav>
    <div class="footer-support"><h3>Hỗ trợ</h3><ul>
      <li><a href="/contact">Liên hệ</a></li><li><a href="/faq">Câu hỏi thường gặp</a></li><li><a href="/qa">Hỏi/đáp</a></li>
    </ul><p><a href="mailto:<?= e($footerSettings['email']) ?>"><?= e($footerSettings['email']) ?></a></p>
      <p><?= e($footerSettings['phone']) ?></p></div>
  </div>
  <div class="footer-bottom"><p><?= e($footerSettings['footer_text']) ?></p></div>
</footer>
