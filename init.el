;;; init.el --- Troy Brumley's init.el -*- lexical-binding: t -*-


;;; Commentary:

;; This is a configuration. While it includes executable code it is
;; not a "program" in the traditional sense. While it is FOR Emacs it
;; is NOT a part of Emacs.


;; In case this should be copyrighted:
;; (c) 2026 Troy Brumley <blametroi@gmail.com>.

;; In case this should be licensed:
;; I release this to the public domain under the terms of the UNLICENSE.


;; With that out of the way, let's get started.


;;;; To be aware of:

;; MacOS 27 and native compilation have some sort of versioning
;; conflict. See (setq native-comp-driver-options ...) after the
;; Code tag.

;; I use some non-elpa packages and am not currently loading them from
;; vc because they have needed minor changes. Specifically odin-mode
;; and the acme-emacs-theme. I also don't like relying on forge
;; copies, they could change, disappear, or be moved to a different
;; forge.


;;;; OVERVIEW:

;; I am running GUI Emacs 31 and its capabilities are assumed
;; throughout. I don't do release checks and fallbacks beyond issuing
;; warnings during initialization.

;; My goals for this configuration:
;; - Native Emacs on MacOS.
;; - Discoverability aids.
;; - Support for my personal taste in languages (C, Odin, Pascal,
;;   Fortran, Scheme, Emacs Lisp, ...).
;; - Eglot (LSP) and Treesitter when available.
;; - Simple word processing via org and markdown.


;; I prefer the XDG directory standards and this configuration can be
;; cloned under ~/.config via "git clone <repository url> emacs". The
;; configuration is broken up into multiple `init-*.el' files under the
;; `lisp' subdirectory. The `site-lisp' directory is meant for things
;; that are in development or not in an ELPA archive.


;; I do not use the "Easy Customization" system for configuration. I do
;; use it for exploration. The customization save file has been renamed
;; to `ignored-custom.el' and is excluded from the repository via
;; `.gitignore'.


;; Setting customizable options should be done via `setopt' or as an
;; entry under the `use-package' `:custom' header.

;; Emacs options are owned or grouped by a feature. These features
;; could be `require'd but is instead invoked via `use-package'.
;; `use-package' can be used to collect the options and keep other
;; initializations (faces, hooks) close to each other.


;; `use-package' can be used on anything that returns t from `featurep'.
;; Emacs itself is a feature (or package), as are `dired', `recentf',
;; `eshell', and etc.


;;;; INSPIRATIONS:

;; There are several good starter/tutorial configurations on Reddit,
;; GitHub, and elsewhere. These are the main sources:

;; 1) Protesilaos "Prot" Stavrou's highly instructive literal
;;    configuration found on his website:

;;    https://protesilaos.com/emacs/dotemacs

;; 2) Ashton Wiersdorf's Emacs-Bedrock  at:

;;    https://codeberg.org/ashton314/emacs-bedrock

;; 3) Steve Purcell's configuration that he posts on GitHub.

;; 4) An old copoy of Tess O'Connor's configuration that I
;;    found somewhere many years back and saved for future
;;    reference.

;; 5) The first really good Emacs introduction/tutorial I
;;    found was by Tu Do (tuhdo at GitHub). See it here:

;;     https://tuhdo.github.io/emacs-tutor.html

;; 6) _Mastering Emacs_ by Mickey Peterson.

;; While I will note either the source or author of any code that I feel
;; should be explicitly credited, you can safely assume that most of the
;; "code" (mainly functions) originated elsewhere.

;; Prefixing functions meant to be used globally with a tag is
;; standard practice. I will change those I find to "my/". This is to
;; identify them as extensions and not to lay claim to the code
;; itself.

;; I claim only the comments, code layout, and any errors I might
;; introduce.


;; For beginners I recommend starting with Emacs-Bedrock. It provides
;; a well documented and structured configuration that is small enough
;; to be grokked by those just getting started with Emacs.


;;;; BUGS AND TO DO:

;; `no-littering' setup is not automatted. Once things are stable
;; switch to use it.

;; See if `visual-file-column' works as I want.

;; Will `flycheck' work with `eglot'? Do I have to do some sort of
;; indirection through `flymake'. Yes, Purcell has some sort helper
;; package, but for now I'll leave things with `flymake'.

;; Settle on a Markdown previewer.

;; Review `minad/tempel' as a snippet and template provider.

;; Check out the year-1984-theme. It is acme like but is actually
;; based on vintage Mac colors.

;; See https://www.jamescherti.com/emacs-the-definitive-guide-to-code-folding/
;; for a good looking code folding configuration. Need to get my
;; programming language stuff set up first.

;; Organize key bindings.

;; Bring C/Eglot/Astyle configuration up to date.

;; ace-window does not recognize the treemacs pane.

;; As noted above, MacOS 27 work-around and figure out how to
;; deal with non-Elpa packages.

;; Emacs Lisp formatting is adding tabs when it shouldn't. I am not sure
;; why.

;; CHANGE LOG:

;; 2026/09/__  Recreated from old configurations with borrowings
;;    to       from Stavrou, Purcell, Wiersdorf, O'Connor,
;; 2026/10/01  Peterson, Cherti, and many others.

;; 2026/10/05  MacOS 27 work around.
;;             Add flag for "don't load site-lisp" items. You must
;;             guard the setup for site-lisp packages with a when.

;; 2026/10/08  Clean up documentation, standardize naming to "my/",
;;             and move the MacOS 27 work around from init.el to
;;             early-init.el.

;; 2026/10/25  Ibuffer setup tweaks, default to GFM for Markdown.

;;; Code:


;;;; Bootstrap and compatibility warnings.

;;;;;; `use-package' is NOT available. ---------------------------------

;; (setopt debug-on-error t)
(require 'cl-lib)

;;;;; Check for and create required directories.

(defvar my/lisp-directory
  (expand-file-name "lisp" user-emacs-directory)
  "The Lisp subdirectory must exist and hold configuration files.")

(defvar my/site-lisp-directory
  (expand-file-name "site-lisp" user-emacs-directory)
  "The site-lisp directory will be created if it does not exist.
If it does not, or it is empty, some parts of this configuration
are skipped or altered.")

(defvar my/site-lisp-missing-or-empty nil
  "This guards against file not found errors during a fresh install.")

(defvar my/use-elpa-theme nil
  "Theme can be loaded from elpa.")

(when (not (file-directory-p my/lisp-directory))
  (error "No subdirectory `lisp' found under user `emacs' directory!"))

(when (not (file-directory-p my/site-lisp-directory))
  (display-warning
   'local-init
   "No subdirectory site-lisp found under user emacs directory! Creating empty site-lisp subdirectory.")
  (make-directory my/site-lisp-directory)
  (setq my/site-lisp-missing-or-empty t))

(when (not my/site-lisp-missing-or-empty)
  (when (< (length (directory-files my/site-lisp-directory nil nil t)) 3)
    (display-warning
     'local-init
     "Subdirectory site-lisp appears to be empty.")
    (setq my/site-lisp-missing-or-empty t)))

;;;;; Add subdirectory `lisp' to the load path.

;; Add `lisp' to `load-path' and define my non-standard macros and
;; functions.

(add-to-list 'load-path (expand-file-name "lisp" user-emacs-directory))
(require 'init-macros-and-functions)


;;;;; Version compatibility checks.

(when (< emacs-major-version 31)
  (error "Emacs version 31 or newer required!"))

(when (not (display-graphic-p))
  (display-warning
   'local-init
   "GUI Emacs is assumed. Some things may break in a TUI."))

(when-not-running-on-macos
 (display-warning
  'local-init
  "MacOS is assumed. Some things likely will break." :warning))


;;;;; Add `site-lisp', its subdirectories, and `lisp's subdirectories to load-path.

(push my/lisp-directory load-path)
(my/add-subdirs-to-load-path my/lisp-directory)

(push my/site-lisp-directory load-path)
(my/add-subdirs-to-load-path my/site-lisp-directory)


;;;;; Configure `package' and `use-package':

;; The `use-package' macro may not be used until this section is
;; finished.

(require 'init-use-package)

;;;;;; `use-package' available. ----------------------------------------


;;;;; Fix up path and environment variables: (Mac only)

;; I only use MacOS and other than a few warnings I don't have any
;; guard clauses or fallback behavior for non Mac use.

(require 'init-macos-shell-environment)


;;;; Configure Emacs and its various built in features:

;;;;; The basics.

(require 'init-emacs)      ;; a whole bunch of general settings
(require 'init-memory)     ;; of history, recent files, etc
(require 'init-movement)   ;; movement/jump helpers avy & ace
(require 'init-mouse)      ;; disable it
(require 'init-confusion)  ;; enable disabled "confusing" commands


;;;;; The not so  basic.

(require 'init-dired)      ;; configure gls, dired behavior
(require 'init-ibuffer)    ;; group buffers by type
(require 'init-searching)  ;; isearch, grep, rg


;; Textual healing.

;; (require 'init-editorconfig)  ;; I am so not a fan.


;;;;; Discoverability aids.

(require 'init-which-free-keys)  ;; key does what exactly
(require 'init-display-helpers)  ;; highlights, line lengths
(require 'init-whitespace)       ;; show it, clean it up
(require 'init-info-readers)     ;;
(require 'init-eldoc)            ;; and eldoc-box
(require 'init-tooltip)          ;; popups


;;;;; Diagnostics, Linting.

(require 'init-spelling)  ;; ispell using aspell backed by mac
(require 'init-flymake)   ;; not sure if I should add flycheck


;;;; Applications and utilities.

(require 'init-org)            ;; because org
(require 'init-markdown)       ;; can't escape it
;; (require 'init-mpages)         ;; a diary of sorts
;; deft? spreadsheet, etc.
(require 'init-treemacs)       ;; treeview for projects
(require 'init-dired-sidebar)  ;; directory treeview/navigation
(require 'init-diff)           ;; basic diff and ediff
(require 'init-dircmp)         ;; compare directories


;;;; Programming and version control:


;;;;; Version control, git, and project management.

(require 'init-vc)         ;; including magit
(require 'init-project)    ;; not projectile


;;;;; Modern language mode infrastructure.

(require 'init-eglot)      ;; lsp
(require 'init-treesit)    ;; better faster language modes
(require 'init-snippets)   ;; yasnippet

;;;;; Shell, compile, format:

(require 'init-shell)      ;; eshell & eat
(require 'init-compile)    ;; as yet unwritten
(require 'init-formatter)  ;; format on save, not lsp formatters


;;;;; Advent of Code mode

;; Mode discovered from Reddit.
;; TODO: factor out to separate init module.

;; Vladimir Kazanov mentioned his `advent-mode' package in
;; r/adventofcode and it looks quite useful. I have made my
;; own fork but I don't expect that any of my changes will
;; be of interest up stream. I like to store the test data
;; and problem statements in directories parallel to the
;; worked solutions.

;; See the README for `advent-mode' for setup instructions.

(use-package advent-mode
  :vc (:url "https://github.com/blametroi/advent-mode")
  :custom
  ;; REQUIRED: where your AoC solutions live
  (advent-root-dir "~/proj/advent-of-code")
  ;; OPTIONAL: Copy these into each new day directory (absolute or
  ;; relative to advent-root-dir)
  ;;
  ;; Some of these are currently empty and will be replaced during
  ;; daily setup.
  (advent-new-files
   '(
     "templates/example.txt"      ;; Walkthrough data from puzzle
     "templates/go.mod"           ;; All github.com/blametroi/solution
     "templates/input.txt"        ;; downloaded live data
     "templates/notes.org"        ;; If needed
     "templates/puzzle.org"       ;; Reformatted from web
     "templates/solution.go"      ;; These need to be worked out
     ))
  ;; OPTIONAL: prefix key for all Advent Mode commands
  (advent-keymap-prefix "C-c a")
  :config
  ;; Enable advent-mode when possible in files under advent-root-dir.
  ;; Otherwise, advent-mode can be enabled locally using
  ;; .dir-locals.el.
  (global-advent-mode 1))


;;;;; Language specific configuration.

(require 'init-c)       ;; it cannae be stopped
(require 'init-cmake)   ;; and friends like ninja.
(require 'init-cobol)   ;; gnu
(require 'init-fortran) ;; 77, IV, F90, F95, Modern
(require 'init-git)     ;; as distinct from the magit application
(require 'init-go)      ;; like c, it is inevitable
(require 'init-lisps)   ;; elisp and code common to schemes

(if my/site-lisp-missing-or-empty
    (message "Skipping odin-mode")
  (progn (message "loading odin-mode")
         (require 'init-odin)))    ;; not an elpa module

;; pascal, python, ruby, assembly, etc.


;;;; Minibuffer and basic completion.

(require 'init-vertico)     ;; vertical lists not horizontal
(require 'init-corfu)       ;; completion in region
(require 'init-cape)        ;; completion at point instead of minibuffer
(require 'init-marginalia)  ;; annotate items in minibuffer

;;;; Icons, themes, faces, and other visuals. *bling*

(setopt custom-safe-themes t)

(require 'init-nerd)      ;; and kind icons


(if my/use-elpa-theme
    (require 'init-elpa-theme)
  (if my/site-lisp-missing-or-empty
      (progn
        (message "Skipping packaged theme and using manoj-dark.")
        ;; The manoj-dark theme could use a few tweaks but it's
        ;; a good built in default.
        (setopt custom-enabled-themes '(manoj-dark))
        (custom-theme-set-faces
         'user
         '(default
           ((t
             (:height 150 :width expanded))))))
    (progn
      (message "Loading local theme.")
      (require 'init-local-theme))))

;;;;; Theme:


;;;; Keybinding:

;; TODO: These are defined in `init-macros-and-functions'. Standardize
;; binding and move to its own section.

(bind-key "C-x 5t" #'my/tear-off-window) ;; defined in i-m-a-f
(define-key global-map "\C-xnf" 'my/narrow-to-focus)

(keymap-set minibuffer-mode-map "TAB" 'minibuffer-complete) ; TAB acts more like how it does in the shell

;; This is meant to have ESC quit out of prompts but it
;; also closes splits.

;; (global-set-key (kbd "<escape>") 'keyboard-escape-quit)

;; On the Mac s-q is the command-Q equivalent. I use both it
;; and M-x 'save-buffers-kill-emacs' to close Emacs. This
;; clears C-x C-c and leaves it available for other uses.

(global-unset-key (kbd "C-x C-c"))

;; The number of times I want a dumb list instead of the
;; smart UI for buffers and directories is zero.

(global-set-key (kbd "C-x C-d") 'dired)
(global-set-key (kbd "C-x C-b") 'ibuffer)

;; Default search to regexp instead of string. TODO: Provide a toggle
;; or string option. Perhaps prefix mode?

(global-set-key (kbd "C-s") 'isearch-forward-regexp)
(global-set-key (kbd "C-r") 'isearch-backward-regexp)

;; Zap 'to' not 'through'. This is the way.

(global-set-key "\M-z" 'zap-up-to-char)

;; Review hippie-expand...
;; (global-set-key (kbd "M-/") 'hippie-expand)


;; Use the Do What I Mean versions of region/word/character functions.

(global-set-key (kbd "C-c d") 'duplicate-dwim)
(global-set-key (kbd "M-c") 'capitalize-dwim)
(global-set-key (kbd "M-l") 'downcase-dwim) ; "lower" case
(global-set-key (kbd "M-u") 'upcase-dwim)

;; ("C-M-d" . up-list) ; confusing name for what looks like "down" to me
;; ("<C-M-backspace>" . backward-kill-sexp)
;; Keymap for buffers (Emacs28)
;; :map ctl-x-x-map
;; ("f" . follow-mode)  ; override `font-lock-update'
;; ("r" . rename-uniquely)
;; ("l" . visual-line-mode)
;;:bind (:map eglot-mode-map
;;          ("C-c c a" . eglot-code-actions)
;;        ("C-c c r" . eglot-rename))


;;;; Things that must be done last.

;; Items grouped here are best done last.

(require 'init-aliases)  ;; do this last

(provide 'init)

;;; init.el ends here.
