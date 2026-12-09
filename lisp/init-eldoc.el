;;; init-eldoc.el --- Enable eldoc and popups -*- lexical-binding: t; -*-

;;; Commentary:

;; One document api to show them all. eldoc-box is pretty handy since
;; I don't like the mini-buffer fluttering up and down.

;; There have been a few issues getting the box sized and located
;; properly with Go under eglot. I have not found a keyboard based
;; way to move the box, nor one to scroll its contents.

;;; Code:

(use-package eldoc
  :after eglot
  :diminish
  :init (global-eldoc-mode))

(use-package eldoc-box
  :pin melpa
  :ensure t
  :after eldoc
  :diminish
  :bind (:map prog-mode-map
              ("C-h D" . eldoc-box-help-at-point))
  :hook (eglot-managed-mode-hook . eldoc-box-hover-mode)
  :custom
  (eldoc-box-max-pixel-width 600)
  (eldoc-box-max-pixel-height 400)
  (eldoc-echo-area-prefer-doc-buffer t)
  (eldoc-echo-area-use-multiline-p nil)
  :custom-face
  (eldoc-box-body ((t (:background "light green"))))
  (eldoc-box-border ((t (:background "DarkGoldenrod4")))))

(provide 'init-eldoc)

;;; init-eldoc.el ends here.
