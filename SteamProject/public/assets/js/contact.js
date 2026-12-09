"use strict";
document.addEventListener("DOMContentLoaded", function () {
  const form = document.getElementById("contactForm");
  if (!form) return;
  const fields = [
    ["name", value => value.length >= 2 && value.length <= 100, "Tên phải từ 2 đến 100 ký tự."],
    ["email", value => value.length <= 254 && /^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(value), "Email không hợp lệ."],
    ["phone", value => value === "" || /^[0-9]{10}$/.test(value), "Số điện thoại phải có 10 chữ số."],
    ["subject", value => value.length >= 5 && value.length <= 150, "Chủ đề phải từ 5 đến 150 ký tự."],
    ["message", value => value.length >= 10 && value.length <= 2000, "Nội dung phải từ 10 đến 2000 ký tự."]
  ];
  function check([id, valid, message]) {
    const input = document.getElementById(id);
    const error = document.getElementById("err-" + id);
    if (!input || !error) return true;
    const ok = valid(input.value.trim());
    error.textContent = ok ? "" : message;
    input.setAttribute("aria-invalid", ok ? "false" : "true");
    return ok;
  }
  fields.forEach(field => {
    const input = document.getElementById(field[0]);
    if (input) input.addEventListener("blur", () => check(field));
  });
  form.addEventListener("submit", event => {
    const ok = fields.map(check).every(Boolean);
    const summary = document.getElementById("contactError");
    if (!ok) {
      event.preventDefault();
      if (summary) { summary.hidden = false; summary.textContent = "Vui lòng kiểm tra thông tin trong biểu mẫu."; }
      const first = form.querySelector('[aria-invalid="true"]');
      if (first) first.focus();
    } else if (summary) { summary.hidden = true; }
  });
});
