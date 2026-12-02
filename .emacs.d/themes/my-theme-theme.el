;;; my-theme-theme.el --- A small personal theme -*- lexical-binding: t; -*-

(deftheme my-theme "A personal theme.")

(custom-theme-set-faces
 'my-theme
 '(default ((t (:foreground "#d8dee9" :background "#20242c"))))
 '(cursor ((t (:background "#88c0d0"))))
 '(region ((t (:background "#3b465a" :extend t))))
 '(secondary-selection ((t (:background "#2e3748" :extend t))))
 '(font-lock-comment-face ((t (:foreground "#7f8c9a" :slant italic))))
 '(font-lock-keyword-face ((t (:foreground "#b48ead" :weight bold))))
 '(font-lock-string-face ((t (:foreground "#a3be8c"))))
 '(font-lock-type-face ((t (:foreground "#d08770"))))
 '(line-number ((t (:foreground "#4c566a" :background "#20242c"))))
 '(line-number-current-line ((t (:foreground "#88c0d0" :background "#20242c" :weight bold))))
 '(mode-line ((t (:foreground "#d8dee9" :background "#2a303c" :box nil))))
 '(mode-line-active ((t (:foreground "#d8dee9" :background "#2a303c" :box nil))))
 '(mode-line-inactive ((t (:foreground "#7f8c9a" :background "#20242c" :box nil)))))

(provide-theme 'my-theme)
