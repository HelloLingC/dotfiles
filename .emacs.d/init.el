;;; -*- lexical-binding: t; -*-

(setq inhibit-startup-message t)
(tool-bar-mode -1)
(menu-bar-mode -1)
(scroll-bar-mode -1)
(setq frame-inhibit-implied-resize t)
(setq frame-resize-pixelwise t)
(add-to-list 'default-frame-alist '(fullscreen . maximized))
(setq display-line-numbers-type 'relative)
(global-display-line-numbers-mode 1)
(fido-vertical-mode 1)
(column-number-mode 1)

;; Smooth scrolling
(pixel-scroll-precision-mode 1)
(setq pixel-scroll-precision-use-momentum nil
      pixel-scroll-precision-large-scroll-height nil
      mouse-wheel-progressive-speed nil
      mouse-wheel-scroll-amount '(1 ((shift) . 1))
      scroll-conservatively 101
      scroll-margin 0
      scroll-preserve-screen-position t)

(set-face-attribute 'default nil :family "Iosevka Extended" :height 140)
(set-face-attribute 'fixed-pitch nil :family "Iosevka Extended" :height 1.0)

(require 'package)
(add-to-list 'package-archives '("melpa" . "https://melpa.org/packages/") t)

(add-to-list 'custom-theme-load-path (expand-file-name "themes/" user-emacs-directory))
(use-package gruvbox-theme
  :ensure t
  :config
  (load-theme 'gruvbox-dark-hard t))

(with-eval-after-load 'face-remap
  (setq global-text-scale-adjust--increment-factor 15))



(cua-mode 1)
(keymap-global-set "C-=" #'global-text-scale-adjust)
(keymap-global-set "C-+" #'global-text-scale-adjust)
(keymap-global-set "C--" #'global-text-scale-adjust)
(keymap-global-set "C-0" #'global-text-scale-adjust)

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

(setopt auto-save-visited-interval 5)
(auto-save-visited-mode 1)

(defun my/auto-save-buffer (&optional buffer)
  "Silently save BUFFER (or current buffer) if it is a modified local file buffer."
  (let ((buf (cond
              ((null buffer) (current-buffer))
              ((bufferp buffer) buffer)
              ((stringp buffer) (get-buffer buffer)))))
    (when (and buf (buffer-live-p buf))
      (with-current-buffer buf
        (when (and buffer-file-name
                   (buffer-modified-p)
                   (not buffer-read-only)
                   (not (file-remote-p buffer-file-name))
                   (file-writable-p buffer-file-name))
          (let ((save-silently t)
                (inhibit-message t))
            (save-buffer)))))))

(defun my/auto-save-all-buffers (&rest _)
  "Silently save all modified, writable local file-visiting buffers."
  (unless (active-minibuffer-window)
    (let ((save-silently t)
          (inhibit-message t))
      (save-some-buffers
       t
       (lambda ()
         (and buffer-file-name
              (buffer-modified-p)
              (not buffer-read-only)
              (not (file-remote-p buffer-file-name))
              (file-writable-p buffer-file-name)))))))

(advice-add 'kill-buffer :before #'my/auto-save-buffer)
(advice-add 'eshell :before #'my/auto-save-all-buffers)
(add-function :after after-focus-change-function
              (lambda ()
                (unless (frame-focus-state)
                  (my/auto-save-all-buffers))))
(add-hook 'window-selection-change-functions #'my/auto-save-all-buffers)

(with-eval-after-load 'dired
  (keymap-set dired-mode-map "<left>" #'dired-up-directory)
  (keymap-set dired-mode-map "<right>" #'dired-find-file))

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

;; idk, but emacs use dvipng for default, change to dvisvgm
(setq org-preview-latex-default-process 'dvisvgm)

;; Programming helpers
(electric-pair-mode 1)
(setq show-paren-delay 0)
(global-auto-revert-mode 1)
(setq completion-preview-idle-delay 0.25)
(add-hook 'prog-mode-hook #'completion-preview-mode)

;;(use-package eglot
;;  :ensure nil
;;  :hook ((c-mode . eglot-ensure)
;;         (c-ts-mode . eglot-ensure))
;;  :custom
;;  (eglot-autoshutdown t))

(setq c-basic-offset 4)

(use-package flycheck
  :ensure t
  :hook ((c-mode . flycheck-mode)
         (c-ts-mode . flycheck-mode))
  :bind (:map flycheck-mode-map
              ("M-n" . flycheck-next-error)
              ("M-p" . flycheck-previous-error)))

(use-package racket-mode
  :ensure t
  :hook (racket-mode . racket-xp-mode)
  :custom
  (racket-xp-after-change-refresh-delay 3)
  (racket-show-functions '(racket-show-echo-area)))

(custom-set-variables
 ;; custom-set-variables was added by Custom.
 ;; If you edit it by hand, you could mess it up, so be careful.
 ;; Your init file should contain only one such instance.
 ;; If there is more than one, they won't work right.
 '(custom-safe-themes
   '("bff893acaaa433e1a1e6692eac668c1aa7fedd5ac35d9f51a9f630c48a60d9aa"
     "61f4e8e3a59071d7ddc8adf7f9314a970be16102b10f08821f67bd7372705131"
     "1b796538c98b986db824a4d911ddd4a3ea0ce9a018248df1b993d074fab89926"
     default))
 '(package-selected-packages '(gruvbox-theme)))
(custom-set-faces
 ;; custom-set-faces was added by Custom.
 ;; If you edit it by hand, you could mess it up, so be careful.
 ;; Your init file should contain only one such instance.
 ;; If there is more than one, they won't work right.
 )
