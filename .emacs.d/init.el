;;; -*- lexical-binding: t; -*-

(setq inhibit-startup-message t)
(setq frame-inhibit-implied-resize t)
(setq frame-resize-pixelwise t)
(add-to-list 'default-frame-alist '(fullscreen . maximized))
(tool-bar-mode -1)
(menu-bar-mode -1)
(scroll-bar-mode -1)
(global-display-line-numbers-mode 1)
(fido-vertical-mode 1)
(keymap-set icomplete-fido-mode-map "TAB" #'icomplete-force-complete)

;; Smooth scrolling
(pixel-scroll-precision-mode 1)
(setq pixel-scroll-precision-use-momentum nil
      pixel-scroll-precision-large-scroll-height nil
      mouse-wheel-progressive-speed nil
      mouse-wheel-scroll-amount '(1 ((shift) . 1))
      scroll-conservatively 101
      scroll-margin 0
      scroll-preserve-screen-position t)

(set-face-attribute 'default nil :height 140)

(add-to-list 'custom-theme-load-path (expand-file-name "themes/" user-emacs-directory))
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
(setq completion-preview-idle-delay 0.25)
(add-hook 'prog-mode-hook #'completion-preview-mode)

(use-package flycheck
  :ensure t
  :hook (prog-mode . flycheck-mode)
  :bind (:map flycheck-mode-map
              ("M-n" . flycheck-next-error)
              ("M-p" . flycheck-previous-error)))

(use-package racket-mode
  :ensure t
  :hook ((racket-mode . racket-xp-mode)
         (racket-mode . (lambda () (flycheck-mode -1))))
  :custom
  (racket-xp-after-change-refresh-delay 3)
  (racket-show-functions '(racket-show-echo-area)))

(defun my/toggle-eshell ()
  "Toggle an Eshell window at the bottom of the frame."
  (interactive)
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
