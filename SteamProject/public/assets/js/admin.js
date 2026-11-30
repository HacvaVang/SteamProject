"use strict";

document.addEventListener("submit", function (event) {
    var form = event.target;
    if (form instanceof HTMLFormElement) {
        var message = form.getAttribute("data-confirm");
        if (message && !window.confirm(message)) {
            event.preventDefault();
        }
    }
});

document.addEventListener("DOMContentLoaded", function () {
    var form = document.getElementById("settingsForm");
    if (!form) { return; }

    // Xem trước ảnh khi chọn file
    function preview(inputId, imgId) {
        var input = document.getElementById(inputId);
        var img = document.getElementById(imgId);
        input.addEventListener("change", function () {
            if (input.files.length > 0) {
                img.src = URL.createObjectURL(input.files[0]);
                img.hidden = false;
            }
        });
    }
    preview("logo", "prevLogo");
    preview("hero_image", "prevHero");

    // Kiểm tra dữ liệu phía client
    function checkImage(id, name) {
        var file = document.getElementById(id).files[0];
        if (!file) { return ""; }
        var types = ["image/png", "image/jpeg", "image/gif", "image/webp"];
        if (types.indexOf(file.type) === -1) { return name + " phải là JPG, PNG, GIF hoặc WEBP."; }
        if (file.size > 2 * 1024 * 1024) { return name + " tối đa 2MB."; }
        return "";
    }

    form.addEventListener("submit", function (event) {
        var errors = [];
        var siteName = document.getElementById("site_name").value.trim();
        var phone = document.getElementById("phone").value.trim();
        var email = document.getElementById("email").value.trim();
        var address = document.getElementById("address").value.trim();
        var intro = document.getElementById("intro").value.trim();

        if (siteName.length < 3 || siteName.length > 50) { errors.push("Tên website phải từ 3 đến 50 ký tự."); }
        if (!/^[0-9 +()-]{9,15}$/.test(phone)) { errors.push("Số điện thoại không hợp lệ."); }
        if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email)) { errors.push("Email không hợp lệ."); }
        if (address.length < 5) { errors.push("Địa chỉ phải có ít nhất 5 ký tự."); }
        if (intro.length < 10) { errors.push("Nội dung giới thiệu phải có ít nhất 10 ký tự."); }

        var e1 = checkImage("logo", "Logo");
        var e2 = checkImage("hero_image", "Banner");
        if (e1) { errors.push(e1); }
        if (e2) { errors.push(e2); }

        if (errors.length > 0) {
            event.preventDefault();
            document.getElementById("settingsError").innerHTML = errors.join("<br>");
            window.scrollTo({ top: 0, behavior: "smooth" });
        }
    });
});