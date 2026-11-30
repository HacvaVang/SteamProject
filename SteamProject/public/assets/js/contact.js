document.addEventListener("DOMContentLoaded", function () {
    var form = document.getElementById("contactForm");
    if (!form) { return; }

    form.addEventListener("submit", function (event) {
        var name = document.getElementById("name").value.trim();
        var email = document.getElementById("email").value.trim();
        var phone = document.getElementById("phone").value.trim();
        var subject = document.getElementById("subject").value.trim();
        var message = document.getElementById("message").value.trim();
        var error = document.getElementById("contactError");
        var msg = "";

        if (name.length < 2) { msg = "Họ tên phải có ít nhất 2 ký tự."; }
        else if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email)) { msg = "Email không hợp lệ."; }
        else if (phone !== "" && !/^[0-9]{10}$/.test(phone)) { msg = "Số điện thoại phải gồm 10 chữ số."; }
        else if (subject.length < 5) { msg = "Chủ đề phải có ít nhất 5 ký tự."; }
        else if (message.length < 10) { msg = "Nội dung phải có ít nhất 10 ký tự."; }

        if (msg !== "") {
            event.preventDefault();
            error.textContent = msg;
            error.hidden = false;
        }
    });
});