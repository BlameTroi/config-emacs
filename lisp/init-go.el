;;; init-go.el --- CHANGE ME -*- lexical-binding: t; -*-

;;; Commentary:

;; Eglot now knows about gopls and other things Go. Some of the
;; following bits are from go.dev's instructions on how to set up gopls
;; in Emacs, while other bits are my own.

;; Additions:

;; Eglot appears to use the project package to determine what is in a
;; project. Project needs to be taught how to recognize a Go project
;; using the go.mod file.

;; I set tab-width to something I find readable. For reasons I do not
;; understand, the various *lang*-ts-modes I have tried do not use
;; their *lang*-ts-mode-indent-offset. For Go and Odin I set the
;; buffer local tab-width to the *lang*-ts value. I had been using
;; .dir-locals.el but I think this is a better approach.

;; Always organize imports on a save.

;; Always reformat the buffer on save. I believe Eglot is calling
;; gofmt for this.

;; Install snippets. I have not configured them yet and so far I have
;; not used them.

;; Get better Go information for eldoc.

;; There are several older melpa packages for Go. I believe most of
;; them are made obsolete by eglot and gopls. The following three may
;; be worth a look:

;; go-add-tags
;; go-direx
;; go-dlv (uses gud)

;;; Code:

;; Properly identify Go project root.

(require 'project)

(defun my/project-find-go-module (dir)
  "From DIR locate a go.mod file. This is the root of a Go project."
  (when-let* ((root (locate-dominating-file dir "go.mod")))
    (cons 'go-module root)))

(cl-defmethod project-root ((project (head go-module)))
  "Extract the project root from PROJECT."
  (cdr project))

(add-hook 'project-find-functions 'my/project-find-go-module)

;; Start Eglot and set tab-width.

(setopt go-ts-mode-indent-offset 3)      ;; this is a personal preference

(defun my/go-configuration ()
  "Tweak and then start eglot."
  (eglot-ensure)
  (setq tab-width go-ts-mode-indent-offset))

(add-hook 'go-ts-mode-hook 'my/go-configuration)

;; Always organize imports on save.

(add-hook 'before-save-hook
          (lambda ()
            (call-interactively 'eglot-code-action-organize-imports))
          nil t)

;; Install eglot-format-buffer as a save hook. The depth of -10 places
;; this before eglot's willSave notification, so that notification
;; reports the actual contents that will be saved.

(defun my/eglot-format-buffer-before-save ()
  "Ask eglot to format the current buffer."
  (add-hook 'before-save-hook #'eglot-format-buffer -10 t))

(add-hook 'go-ts-mode-hook #'my/eglot-format-buffer-before-save)

;; I am not really using snippets yet.

(use-package go-snippets
  :ensure t)

;; Better documentation for eldoc.

(use-package go-eldoc
  :ensure t
  :after eldoc
  :diminish
  :hook (go-mode . go-eldoc-setup))

(provide 'init-go)

;;; init-go.el ends here.
