;;; my-theme-theme.el --- A small personal theme -*- lexical-binding: t; -*-

(deftheme my-theme "A personal theme.")

(custom-theme-set-faces
 'my-theme
 '(default ((t (:foreground "#d8dee9" :background "#14171d"))))
 '(cursor ((t (:background "#88c0d0"))))
 '(region ((t (:background "#2a3446" :extend t))))
 '(secondary-selection ((t (:background "#202736" :extend t))))
 '(font-lock-comment-face ((t (:foreground "#6c7a89" :slant italic))))
 '(font-lock-keyword-face ((t (:foreground "#b48ead" :weight bold))))
 '(font-lock-string-face ((t (:foreground "#a3be8c"))))
 '(font-lock-type-face ((t (:foreground "#d08770"))))
 '(line-number ((t (:foreground "#434c5e" :background "#14171d"))))
 '(line-number-current-line ((t (:foreground "#88c0d0" :background "#14171d" :weight bold))))
 '(mode-line ((t (:foreground "#d8dee9" :background "#1d222b" :box nil))))
 '(mode-line-active ((t (:foreground "#d8dee9" :background "#1d222b" :box nil))))
 '(mode-line-inactive ((t (:foreground "#6c7a89" :background "#14171d" :box nil)))))

(provide-theme 'my-theme)
