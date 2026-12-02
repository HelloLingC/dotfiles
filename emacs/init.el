;;; -*- lexical-binding: t; -*-

(setq inhibit-startup-message t)
(setq frame-inhibit-implied-resize t)
(setq frame-resize-pixelwise t)
(add-to-list 'default-frame-alist '(fullscreen . maximized))
(tool-bar-mode -1)
(menu-bar-mode -1)
(scroll-bar-mode -1)
(global-display-line-numbers-mode 1)
;; (fido-vertical-mode 1)
;; (keymap-set icomplete-fido-mode-map "TAB" #'icomplete-force-complete)

;; Smooth scrolling
(pixel-scroll-precision-mode 1)
(setq pixel-scroll-precision-use-momentum nil
      pixel-scroll-precision-interpolation-factor 1.0
      pixel-scroll-precision-large-scroll-height 40.0
      mouse-wheel-progressive-speed nil
      mouse-wheel-scroll-amount '(1 ((shift) . 1))
      scroll-conservatively 101
      scroll-margin 3
      scroll-preserve-screen-position t)

;;(set-face-attribute 'default nil :family "Isovka")
(set-face-attribute 'default nil :height 140)


(add-to-list 'custom-theme-load-path "~/.emacs.d/themes/")
(load-theme 'my-theme t)

(with-eval-after-load 'face-remap
  (setq global-text-scale-adjust--increment-factor 15))

(cua-mode 1)
(keymap-global-set "C-=" #'global-text-scale-adjust)
(keymap-global-set "C-+" #'global-text-scale-adjust)
(keymap-global-set "C--" #'global-text-scale-adjust)
(keymap-global-set "C-0" #'global-text-scale-adjust)
(keymap-global-set "C-<left>" #'previous-buffer)
(keymap-global-set "C-<right>" #'next-buffer)
(keymap-global-set "C-s" #'save-buffer)
(keymap-global-set "C-x C-b" #'ibuffer)

(setq dired-kill-when-opening-new-dired-buffer t)
(setq dired-listing-switches "-alh --group-directories-first")
(add-hook 'dired-mode-hook #'auto-revert-mode)
;; (add-hook 'dired-mode-hook #'dired-hide-details-mode)

(let ((backup-dir (expand-file-name "backups/" user-emacs-directory))
      (autosave-dir (expand-file-name "auto-saves/" user-emacs-directory)))
  (make-directory backup-dir t)
  (make-directory autosave-dir t)
  (setq backup-directory-alist `(("." . ,backup-dir))
        auto-save-file-name-transforms `((".*" ,autosave-dir t))
        create-lockfiles nil))

(setq auto-save-visited-interval 5)
(auto-save-visited-mode 1)

(with-eval-after-load 'dired
  (keymap-set dired-mode-map "<left>" #'dired-up-directory)
  (keymap-set dired-mode-map "<right>" #'dired-find-file)
  (keymap-set dired-mode-map "/" #'dired-isearch-filenames))

(use-package org
  :ensure nil
  :bind (("C-c a" . org-agenda)
         ("C-c c" . org-capture))
  :hook (org-mode . visual-line-mode)
  :custom
  (org-directory "~/org")
  (org-default-notes-file "~/org/inbox.org")
  (org-agenda-files '("~/org/inbox.org"))
  (org-capture-templates
   '(("n" "Note" entry
      (file+headline "~/org/inbox.org" "Notes")
      "* %?\n%U\n")
     ("t" "Todo" entry
      (file+headline "~/org/inbox.org" "Tasks")
      "* TODO %?\n%U\n")
     ("j" "Journal" entry
      (file+olp+datetree "~/org/journal.org")
      "* %<%H:%M> %?\n")))
  (org-startup-indented t)
  (org-hide-emphasis-markers t)
  (org-ellipsis "[...]")
  (org-return-follows-link t)
  (org-log-done 'time))

;; Programming helpers
(electric-pair-mode 1)
(setq show-paren-delay 0)
(global-auto-revert-mode 1)
(add-hook 'prog-mode-hook #'completion-preview-mode)

(use-package flycheck
  :ensure t
  :hook (prog-mode . flycheck-mode)
  :bind (:map flycheck-mode-map
              ("M-n" . flycheck-next-error)
              ("M-p" . flycheck-previous-error)))

(defun my/toggle-eshell ()
  "Toggle an Eshell window at the bottom of the frame."
  (inTeractive)
  (let ((buf (get-buffer "*eshell*")))
    (cond
     ((eq major-mode 'eshell-mode)
      (if (> (count-windows) 1)
          (delete-window)
        (previous-buffer)))
     ((and buf (get-buffer-window buf))
      (delete-window (get-buffer-window buf)))
     (t
      (let ((win (split-window-below (floor (* 0.7 (window-total-height))))))
        (select-window win)
        (eshell))))))

(use-package eshell
  :ensure nil
  :bind ("C-t" . my/toggle-eshell)
  :hook (eshell-mode . (lambda ()
                         (display-line-numbers-mode -1)
                         (keymap-local-set "C-p" #'eshell-previous-input)
                         (keymap-local-set "C-n" #'eshell-next-input)
                         (keymap-local-set "C-l" #'eshell/clear)))
  :custom
  (eshell-banner-message "")
  (eshell-scroll-to-bottom-on-input 'this)
  (eshell-hist-ignoredups t)
  (eshell-history-size 10000)
  (eshell-destroy-buffer-when-process-dies t))

(custom-set-variables
 ;; custom-set-variables was added by Custom.
 ;; If you edit it by hand, you could mess it up, so be careful.
 ;; Your init file should contain only one such instance.
 ;; If there is more than one, they won't work right.
 '(package-selected-packages '(flycheck)))
(custom-set-faces
 ;; custom-set-faces was added by Custom.
 ;; If you edit it by hand, you could mess it up, so be careful.
 ;; Your init file should contain only one such instance.
 ;; If there is more than one, they won't work right.
 )
