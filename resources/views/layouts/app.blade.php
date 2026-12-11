<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>@yield('title', '汉字课堂') · 汉字课堂</title>
<link rel="icon" type="image/png" sizes="32x32" href="/assets/icons/favicon-32.png">
<link rel="icon" href="/favicon.ico" sizes="any">
<link rel="apple-touch-icon" sizes="180x180" href="/assets/icons/apple-touch-icon.png">
<script src="/js/apply-settings.js"></script>
<link rel="preconnect" href="https://fonts.googleapis.com">
<link href="https://fonts.googleapis.com/css2?family=Outfit:wght@400;500;600;700&family=Noto+Serif+SC:wght@500;700&display=swap" rel="stylesheet">
<link rel="stylesheet" href="/css/tokens.css">
<link rel="stylesheet" href="/css/hsk-version.css">
<link rel="stylesheet" href="/css/app.css">
<link rel="stylesheet" href="/css/components.css">
<link rel="stylesheet" href="/css/fx.css">
@stack('head')
<!-- Google Analytics (GA4, property "lorsothy.app"); loads only on *.lorsothy.app -->
<script>
  (function (id) {
    if (!/(^|\.)lorsothy\.app$/.test(location.hostname)) return;
    var s = document.createElement("script");
    s.async = true;
    s.src = "https://www.googletagmanager.com/gtag/js?id=" + id;
    document.head.appendChild(s);
    window.dataLayer = window.dataLayer || [];
    window.gtag = function () { window.dataLayer.push(arguments); };
    window.gtag("js", new Date());
    window.gtag("config", id);
  })("G-1Z2KFM55CP");
</script>
</head>
<body>
<a class="skip" href="#main">Skip to content</a>
<x-app-header />
<main id="main" class="page">@yield('content')</main>
<script src="/js/audio-service.js"></script>
<script src="/js/pinyin-tones.js"></script>
<script src="/js/chrome.js"></script>
<script src="/js/fx.js"></script>
@stack('scripts')
@auth<script src="/js/sync.js" data-csrf="{{ csrf_token() }}"></script>@endauth
</body>
</html>
