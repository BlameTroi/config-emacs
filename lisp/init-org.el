;;; init-org.el --- A minimal org setup -*- lexical-binding: t; -*-

;;; Commentary:

;; This was a minimal setup. I didn't expect to do a lot of work in org,
;; but I find Markdown unsatisfying.

;; Prot and Zamboni are primary sources.

;;; Code:


(use-package org
  :ensure t
  :defer t
  :mode ("\\.org\\'" . org-mode)
  :init
  (setq org-dir (substitute-in-file-name "$HOME/org"))
  (if (not (file-directory-p org-dir))
      (make-directory org-dir))
  :hook
  (org-mode . (lambda () (auto-fill-mode -1)
		(org-indent-mode)
		(visual-line-mode)
		(variable-pitch-mode)))
  :custom
  ;; (org-support-shift-select 'always) ;; no, let's be standard
  (org-directory             org-dir)
  (org-agenda-files          (file-name-concat org-dir "agenda"))
  (org-log-done              'time)
  (org-return-follows-link   t)
  (org-hide-emphasis-markers nil)
  (org-fontify-done-headline nil)  ;; experimenting with visuals
  (org-fontify-todo-headline nil)
  (org-indent-indentation-per-level 3) ;; default is 2
  ;; some sample keybinds and a template to use for use-package
  ;; :bind (:map
  ;;        corfu-map
  ;;        ("SPC" . corfu-insert-separator)
  ;;        ("C-n" . corfu-next)
  ;;        ("C-p" . corfu-previous))
  ;; ;; Remap the change priority keys to use the UP or DOWN key
  ;; (define-key org-mode-map (kbd "C-c <up>") 'org-priority-up)
  ;; (define-key org-mode-map (kbd "C-c <down>") 'org-priority-down)
  ;; ;; Shortcuts for storing links, viewing the agenda, and starting a capture
  ;; (define-key global-map "\C-cl" 'org-store-link)
  ;; (define-key global-map "\C-ca" 'org-agenda)
  ;; (define-key global-map "\C-cc" 'org-capture)
  ;; ;; When you want to change the level of an org item, use SMR
  ;; (define-key org-mode-map (kbd "C-c C-g C-r") 'org-shiftmetaright)
  )

(use-package org-modern
  :ensure t
  :after org
  :defer t)

(use-package org-bullets
  :ensure t
  :after org-modern
  :hook (org-mode . (lambda () (org-bullets-mode) (visual-line-mode)))
  :defer t)

(font-lock-add-keywords
 'org-mode
 '(("^ *\\([-]\\) "
    (0 (prog1 () (compose-region (match-beginning 1) (match-end 1) "•"))))))

(let*
    ((variable-tuple
      (cond
       ;; Currently Lucida Grande is found first.
       ((x-list-fonts "Source Sans Pro") '(:font "Source Sans Pro"))
       ((x-list-fonts "Lucida Grande")   '(:font "Lucida Grande"))
       ((x-list-fonts "Verdana")         '(:font "Verdana"))
       ((x-family-fonts "Sans Serif")    '(:family "Sans Serif"))
       (nil (warn "Cannot find a Sans Serif Font.  Install Source Sans Pro."))))
     (base-font-color     (face-foreground 'default nil 'default))
     (headline           `(:inherit default :weight bold :foreground ,base-font-color)))

  (custom-theme-set-faces
   'user
   `(org-level-8 ((t (,@headline ,@variable-tuple))))
   `(org-level-7 ((t (,@headline ,@variable-tuple))))
   `(org-level-6 ((t (,@headline ,@variable-tuple))))
   `(org-level-5 ((t (,@headline ,@variable-tuple))))
   `(org-level-4 ((t (,@headline ,@variable-tuple :height 1.1))))
   `(org-level-3 ((t (,@headline ,@variable-tuple :height 1.25))))
   `(org-level-2 ((t (,@headline ,@variable-tuple :height 1.5))))
   `(org-level-1 ((t (,@headline ,@variable-tuple :height 1.75))))
   `(org-document-title ((t (,@headline ,@variable-tuple :height 2.0 :underline nil))))))

;; Fixed pitch should be similar to default
  (custom-theme-set-faces
   'user
   '(variable-pitch ((t (:family "Sans Serif" :height 180 :weight thin))))
   '(fixed-pitch
     ((t
       (:family "CaskaydiaMono Nerd Font" :foundry "nil" :width normal
		:height 160 :weight regular :slant normal :underline nil
		:overline nil :extend nil :strike-through nil :box nil
		:inverse-video nil :foreground "#444444" :background
		"#FFFFE8" :stipple nil :inherit nil)))))

  (custom-theme-set-faces
   'user
   '(org-block ((t (:inherit fixed-pitch))))
   '(org-code ((t (:inherit (shadow fixed-pitch)))))
   '(org-document-info ((t (:foreground "dark orange"))))
   '(org-document-info-keyword ((t (:inherit (shadow fixed-pitch)))))
   '(org-indent ((t (:inherit (org-hide fixed-pitch)))))
   '(org-link ((t (:foreground "royal blue" :underline t))))
   '(org-meta-line ((t (:inherit (font-lock-comment-face fixed-pitch)))))
   '(org-property-value ((t (:inherit fixed-pitch))) t)
   '(org-special-keyword ((t (:inherit (font-lock-comment-face fixed-pitch)))))
   '(org-table ((t (:inherit fixed-pitch :foreground "#83a598"))))
   '(org-tag ((t (:inherit (shadow fixed-pitch) :weight bold :height 0.8))))
   '(org-verbatim ((t (:inherit (shadow fixed-pitch))))))

(provide 'init-org)

;;; init-org.el ends here.
