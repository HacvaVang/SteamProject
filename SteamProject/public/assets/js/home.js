// Slider trang chủ (JS thuần, không dùng thư viện)
document.addEventListener('DOMContentLoaded', function () {
    var slider = document.getElementById('homeSlider');
    if (!slider) {
        return;
    }

    var slides = slider.querySelectorAll('.slide');
    var dots = slider.querySelectorAll('.dot');
    var current = 0;
    var timer = null;

    // Hiện slide thứ n
    function showSlide(n) {
        if (n < 0) { n = slides.length - 1; }
        if (n >= slides.length) { n = 0; }

        for (var i = 0; i < slides.length; i++) {
            slides[i].classList.remove('active');
            dots[i].classList.remove('active');
        }

        slides[n].classList.add('active');
        dots[n].classList.add('active');
        current = n;
    }

    // Tự chuyển slide sau 5 giây
    function startAuto() {
        stopAuto();
        timer = setInterval(function () {
            showSlide(current + 1);
        }, 5000);
    }

    function stopAuto() {
        if (timer) {
            clearInterval(timer);
            timer = null;
        }
    }

    slider.querySelector('.prev').addEventListener('click', function () {
        showSlide(current - 1);
        startAuto();
    });

    slider.querySelector('.next').addEventListener('click', function () {
        showSlide(current + 1);
        startAuto();
    });

    for (var i = 0; i < dots.length; i++) {
        (function (index) {
            dots[index].addEventListener('click', function () {
                showSlide(index);
                startAuto();
            });
        })(i);
    }

    // Rê chuột vào thì dừng, rời ra thì chạy tiếp
    slider.addEventListener('mouseenter', stopAuto);
    slider.addEventListener('mouseleave', startAuto);

    startAuto();
});
