<?php
/* Admin icon set (static trusted markup, no user input). Stroke style comes from CSS. */
function adminIcon(string $name, string $class = ''): string
{
    static $paths = [
        'grid'    => '<path d="M4 4h7v7H4zM14 4h6v4h-6zM14 11h6v9h-6zM4 14h7v6H4z"/>',
        'news'    => '<path d="M5 4h11v16H5zM16 8h3v10a2 2 0 0 1-2 2M8 8h5M8 12h5M8 16h3"/>',
        'chat'    => '<path d="M4 5h16v11H9l-5 4zM8 9h8M8 12h5"/>',
        'orders'  => '<path d="M4 5h16v15H4zM8 9h8M8 13h8M8 17h4"/>',
        'faq'     => '<circle cx="12" cy="12" r="8"/><path d="M9.8 9a2.3 2.3 0 1 1 3.8 1.7c-1 .8-1.6 1.2-1.6 2.8M12 17h.01"/>',
        'home'    => '<path d="M3 11 12 4l9 7M5 10v10h14V10M9 20v-6h6v6"/>',
        'doc'     => '<path d="M4 5h16v14H4zM8 9h8M8 13h5"/>',
        'settings' => '<circle cx="12" cy="12" r="3"/><path d="m19.4 15 .1.1 1.4 1.1-1.4 2.4-1.7-.7a7.8 7.8 0 0 1-1.6.9l-.3 1.8h-2.8l-.3-1.8a7.8 7.8 0 0 1-1.6-.9l-1.7.7-1.4-2.4 1.4-1.1a7 7 0 0 1 0-1.9l-1.4-1.1 1.4-2.4 1.7.7a7.8 7.8 0 0 1 1.6-.9l.3-1.8h2.8l.3 1.8a7.8 7.8 0 0 1 1.6.9l1.7-.7 1.4 2.4-1.4 1.1a7 7 0 0 1 0 1.8z"/>',
        'contacts' => '<path d="M16 20v-1.5a3.5 3.5 0 0 0-3.5-3.5h-5A3.5 3.5 0 0 0 4 18.5V20M10 11a3.5 3.5 0 1 0 0-7 3.5 3.5 0 0 0 0 7zM17 11a3 3 0 0 0 0-6M20 20v-1.5a3.5 3.5 0 0 0-2.5-3.4"/>',
        'star'    => '<path d="m12 3 2.2 5.2 5.6.5-4.3 3.6 1.3 5.5-4.8-2.9-4.8 2.9 1.3-5.5-4.3-3.6 5.6-.5z"/>',
        'star2'   => '<path d="m12 3 2.7 5.5 6.1.9-4.4 4.3 1 6.1-5.4-2.9-5.4 2.9 1-6.1-4.4-4.3 6.1-.9z"/>',
        'zoom'    => '<circle cx="11" cy="11" r="6"/><path d="m16 16 4 4M8 11h6"/>',
        'search'  => '<circle cx="11" cy="11" r="6"/><path d="m16 16 4 4"/>',
        'clock'   => '<circle cx="12" cy="12" r="8"/><path d="M12 8v4l3 2"/>',
        'check'   => '<path d="m5 12 5 5 9-10"/>',
        'x'       => '<path d="M6 6l12 12M18 6 6 18"/>',
        'tag'     => '<path d="M4 4h8l8 8-8 8-8-8zM8.5 8.5h.01"/>',
    ];

    return '<svg class="' . e($class) . '" viewBox="0 0 24 24" aria-hidden="true">' . ($paths[$name] ?? '') . '</svg>';
}