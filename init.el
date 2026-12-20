;;; -*- lexical-binding: t -*-

;; Minimal Emacs v6.0
;; ===========================================================================

;; https://systemcrafters.net/emacs-from-scratch/the-best-default-settings/
;; components in this file are used for
;; - org-mode
;; - prog-mode


;; ===========================================================================
;; Unclutter startup
;; ===========================================================================
(setq inhibit-startup-message t)

(menu-bar-mode   -1)
(tool-bar-mode   -1)
(scroll-bar-mode -1)

;; ===========================================================================
;; Package manager: straight.el
;; https://jeffkreeftmeijer.com/emacs-straight-use-package/
;; ===========================================================================
(defvar bootstrap-version)
(let ((bootstrap-file
       (expand-file-name
        "straight/repos/straight.el/bootstrap.el"
        (or (bound-and-true-p straight-base-dir)
            user-emacs-directory)))
      (bootstrap-version 7))
  (unless (file-exists-p bootstrap-file)
    (with-current-buffer
        (url-retrieve-synchronously
         "https://raw.githubusercontent.com/radian-software/straight.el/develop/install.el"
         'silent 'inhibit-cookies)
      (goto-char (point-max))
      (eval-print-last-sexp)))
  (load bootstrap-file nil 'nomessage))

;; use-package
;; ---------------------------------------------------------------------------
(straight-use-package 'use-package)

;; straight
;; ---------------------------------------------------------------------------
(use-package straight
  ;; package manager, see code in early-init.el
  :custom
  (straight-use-package-by-default t) ;; Use straight.el by default
  )

;; ===========================================================================
;; Git related packages
;; ===========================================================================

;; magit
;; ---------------------------------------------------------------------------
(use-package magit
  ;; git interface: install as early as possible to avoid issues
  :ensure t
  :config
  ;; https://www.reddit.com/r/emacs/comments/179t67l/comment/k5b56i2/
  ;; this will open magit full screen and return to previous buffer when done
  (setq magit-display-buffer-function 'magit-display-buffer-fullframe-status-topleft-v1)
  (setq magit-bury-buffer-function 'magit-restore-window-configuration)
  )

;; git-gutter
;; https://ianyepan.github.io/posts/emacs-git-gutter/
;; ---------------------------------------------------------------------------
(use-package git-gutter
	:hook (prog-mode . git-gutter-mode)
	:config
	(setq git-gutter:update-interval 0.02))

(use-package git-gutter-fringe)


(define-fringe-bitmap 'git-gutter-fr:added [224] nil nil '(center repeated))
(define-fringe-bitmap 'git-gutter-fr:modified [224] nil nil '(center repeated))
(define-fringe-bitmap 'git-gutter-fr:deleted [128 192 224 240] nil nil 'bottom)


;; ===========================================================================
;; Org related packages
;; ===========================================================================

;; org-mode
;; https://orgmode.org/
;; ---------------------------------------------------------------------------
(use-package org
  ;; use the latest version for org-roam
  :init
  (setq
   org-log-into-drawer t
   org-use-speed-commands t
   )

  
  :config
  ;;(add-hook 'org-mode-hook 'org-indent-mode)
  (add-hook 'org-mode-hook 'turn-on-auto-fill)

  ;; needed for makefiles
  ;; to ensure tangle does not mess with the TAB indentations
  (setq org-src-preserve-indentation t)
  
  ;; babel
  ;; https://orgmode.org/worg/org-contrib/babel/
  ;; https://eschulte.github.io/org-scraps/
  (org-babel-do-load-languages
   'org-babel-load-languages
   '((python . t)
     (shell . t)
     (C . t)
     (makefile . t)
     ))
)

(org-babel-load-file (expand-file-name "~/Config/dotEmacsV6/babel/org-mode.org"))
(org-babel-load-file (expand-file-name "~/Config/dotEmacsV6/babel/org-jrnl.org"))
(org-babel-load-file (expand-file-name "~/Config/dotEmacsV6/babel/org-keys.org"))

;; ===========================================================================
;; markdown packages
;; ===========================================================================

(use-package markdown-mode
  :ensure t
  :mode ("README\\.md\\'" . gfm-mode)
  :init (setq markdown-command "multimarkdown")
  :bind (:map markdown-mode-map
         ("C-c C-e" . markdown-do)))

;; ===========================================================================
;; dired
;; ===========================================================================
(org-babel-load-file (expand-file-name "~/Config/dotEmacsV6/babel/dired.org"))

;; ===========================================================================
;; ibuffer
;; ===========================================================================

(org-babel-load-file (expand-file-name "~/Config/dotEmacsV6/babel/ibuffer.org"))

;; ===========================================================================
;; ediff
;; ===========================================================================

(org-babel-load-file (expand-file-name "~/Config/dotEmacsV6/babel/ediff.org"))

;; ===========================================================================
;; minibuffer packages
;; ===========================================================================
;; https://alexforsale.github.io/posts/emacs-vertico/
;; https://prelude.emacsredux.com/en/stable/modules/vertico/ 

;; vertico
;; ---------------------------------------------------------------------------
(use-package vertico
  ;; single column mini-buffer
  :config
  (vertico-mode t))

;; orderless
;; ---------------------------------------------------------------------------
(use-package orderless
  ;; mini-buffer regex search tokens in any order
  :ensure t
  :custom
  (completion-styles '(orderless basic))
  (completion-category-overrides '((file (styles basic partial-completion)))))

;; marginalia
;; ---------------------------------------------------------------------------
(use-package marginalia
  ;; adds notes to mini-buffer items
  :bind
  (:map minibuffer-local-map
        ("M-A" . marginalia-cycle))
  ;; The :init section is always executed.
  ;; Marginalia must be activated in the :init section of use-package such that
  ;; the mode gets enabled right away. Note that this forces loading the
  ;; package.
  :init
  (marginalia-mode))


;; consult
;; this package allows you to preview
;; ---------------------------------------------------------------------------
(use-package consult
  ;; mini-buffer is previewed in the edit window
  :config
  (consult-customize consult-buffer :sort t)
  ;; need this for consult-recent-file
  (recentf-mode)
  )


;; ===========================================================================
;; Completion Packages
;; ===========================================================================
;; corfu
;; https://github.com/minad/corfu
;;
;; - see github for other config options
;; - use TAB to invoke corfu
;; - in C-mode hit ESC then TAB
;; ......................................................................
(use-package corfu
  ;; Enable Corfu only for certain modes. See also `global-corfu-modes'.
  :hook ((prog-mode . corfu-mode))         

  ;; Use TAB for cycling, default is `corfu-complete'.
  :bind
  (:map corfu-map
        ("TAB" . corfu-next)
        ([tab] . corfu-next)
        ("S-TAB" . corfu-previous)
        ([backtab] . corfu-previous))

  ;; Enable optional extension modes:
  :init
  (corfu-popupinfo-mode)
  )

;; A few more useful configurations...
(use-package emacs
  :custom
  ;; TAB cycle if there are only few candidates
  ;; (completion-cycle-threshold 3)

  ;; Enable indentation+completion using the TAB key.
  ;; `completion-at-point' is often bound to M-TAB.
  (tab-always-indent 'complete)

  ;; Emacs 30 and newer: Disable Ispell completion function.
  ;; Try `cape-dict' as an alternative.
  (text-mode-ispell-word-completion nil)

  ;; Hide commands in M-x which do not apply to the current mode.  Corfu
  ;; commands are hidden, since they are not used via M-x. This setting is
  ;; useful beyond Corfu.
  (read-extended-command-predicate #'command-completion-default-include-p))

;; ===========================================================================
;; end completion packages
;; ===========================================================================



;; ===========================================================================
;; Current line and line numbers
;; ===========================================================================

;; Set line numbers
;; ---------------------------------------------------------------------------
(setq display-line-numbers-width-start '5)
(setq display-line-numbers-type 'visual)
(setq display-line-numbers 'relative)

;; Always display line numbers
;; ---------------------------------------------------------------------------
(global-display-line-numbers-mode)

;; Make the current line number more apparent
;; ---------------------------------------------------------------------------
(set-face-attribute 'line-number-current-line nil
		    :foreground "#ECEFF4"
		    :background "black")

;; Highlight current line
;; --------------------------------------------------------------
(global-hl-line-mode 1)



;; ==============================================================
;; themes fonts and icons
;; ==============================================================

;; fonts
;; --------------------------------------------------------------
(set-frame-font "Roboto Mono Nerd Font-12" nil t)

(set-face-attribute 'default nil
                    :family "0xProto Nerd Font Mono"
                    :height 140)

(set-face-attribute 'variable-pitch nil
                    :family "0xProto Nerd Font Mono")

(set-face-attribute 'fixed-pitch nil
                    :font "0xProto Nerd Font Mono"
                    :height 120)


(set-face-attribute 'org-block nil
                    :font "0xProto Nerd Font Mono"
                    :height 110)

;; set non edit mode fonts
;; ..............................................................
(add-hook 'dired-mode-hook
          (lambda ()
            (face-remap-add-relative 'default
				     :family "0xProto Nerd Font Mono"
				     :height 120)))

(add-hook 'ibuffer-mode-hook
          (lambda ()
            (face-remap-add-relative 'default
				     :family "0xProto Nerd Font Mono"
				     :height 120)
             (setq line-spacing 6)
            ))

(add-hook 'shell-mode-hook
          (lambda ()
            (setq-local buffer-face-mode-face
			'(:family "0xProto Nerd Font Mono" :height 120))
            (buffer-face-mode 1)
            ))

(add-hook 'imenu-list-major-mode-hook
          (lambda ()
            ;; Change the font family and height (size * 10) locally
            (face-remap-add-relative 'default
                                     :family "0xProto Nerd Font Mono"
                                     :height 120)
            (setq line-spacing 6)
            ))


;; nerd-icons
;;   M-x nerd-icons-install-fonts
;;   https://github.com/rainstormstudio/nerd-icons.el
;; ---------------------------------------------------------------------------
(use-package nerd-icons
  ;; standardize the icons for doom modeline
  )


;; doom-themes
;;   https://github.com/doomemacs/themes
;; ---------------------------------------------------------------------------
(use-package doom-themes
  ;; recomended for doom-modeline
  :ensure t
  :config
  ;; Global settings (defaults)
  (setq doom-themes-enable-bold t    ; if nil, bold is universally disabled
        doom-themes-enable-italic t) ; if nil, italics is universally disabled
  (load-theme 'doom-one t))

;; lambda-themes
;;   https://github.com/Lambda-Emacs/lambda-themes
;;
;;   This theme uses less colors
;; ---------------------------------------------------------------------------
;; (use-package lambda-themes
;;   :straight (:type git :host github :repo "lambda-emacs/lambda-themes") 
;;   :custom
;;   (lambda-themes-set-italic-comments t)
;;   (lambda-themes-set-italic-keywords t)
;;   (lambda-themes-set-variable-pitch nil) 
;;   :config
;;   ;; load preferred theme 
;;   (load-theme 'lambda-dark-faded))

;; nicer theme
;; (straight-use-package 'catppuccin-theme)
;; (load-theme 'catppuccin :no-confirm)

;; ===========================================================================
;; modeline
;; ===========================================================================

;; pkg: doom-modeline
;;   https://github.com/seagle0128/doom-modeline
;; ---------------------------------------------------------------------------
(use-package doom-modeline
  ;; eyecandy modeline
  :ensure t
  :init
  (if (not (display-graphic-p))
      (setq doom-modeline-icon nil))
  :config
  (setq doom-modeline-project-detection 'auto)

  (doom-modeline-mode t)
  
  (progn
    ;; Enable the time and date in the modeline
    (display-time-mode 1)
    ;; Customize doom-modeline to show the time icon 
    (setq doom-modeline-time-icon nil)
    ;; Customize Emacs display-time to show the day and date
    (setq display-time-day-and-date t)
    (setq display-time-format "%Y-%m-%d %a %H:%M")
    )

  (setq akh-modeline-color 'blue)
  (cond
   ((string= akh-modeline-color 'red)    (set-face-attribute 'mode-line nil :background "#bf616a" ))
   ((string= akh-modeline-color 'orange) (set-face-attribute 'mode-line nil :background "#d08770" ))
   ((string= akh-modeline-color 'yellow) (set-face-attribute 'mode-line nil :background "#ebcb8b" ))
   ((string= akh-modeline-color 'green)  (set-face-attribute 'mode-line nil :background "#a3be8c" ))
   ((string= akh-modeline-color 'purple) (set-face-attribute 'mode-line nil :background "#b48ead" ))
   ((string= akh-modeline-color 'blue)   (set-face-attribute 'mode-line nil :background "#5E81AC" ))
   )

  (setq doom-modeline-height 1) ; optional

  (if (facep 'mode-line-active)
      (set-face-attribute 'mode-line-active nil :family "Lilex Nerd Font Mono Bold" :height 120)
    (set-face-attribute 'mode-line nil :family "Lilex Nerd Font Mono Bold" :height 120))

  (set-face-attribute 'mode-line-inactive nil
                      :family "Lilex Nerd Font Mono" :height 120
                      :background "#2E3440" 
                      :box nil)
    )


;; ===========================================================================
;; sidebars
;; ============================================================================
(use-package all-the-icons
  ;; neotree can use both all-the-icons and nerd-icons
  ;; M-x all-the-icons-install-fonts
  )


(use-package neotree
  :ensure t
  :defer t
;;  :bind ("<f8>" . neotree-toggle)
  :config
  (setq neo-smart-open t)
  )

(define-prefix-command 'neotree-map)
(global-set-key         (kbd "<f8>") 'neotree-map)
(define-key neotree-map (kbd "<f8>")  #'neotree-toggle)
(define-key neotree-map (kbd "f")     #'neotree-find)
(define-key neotree-map (kbd "r")     #'neotree-refresh)
(define-key neotree-map (kbd ".")     #'neotree-hidden-file-toggle)

(add-hook 'neotree-mode-hook
          (lambda ()
            (setq buffer-face-mode-face '(:family "Lilex Nerd Font Mono" :height 120))
            (setq neo-window-width 30)      ; set width
            (setq neo-smart-open t)         ; Focus current file when NeoTree opens
            (setq neo-autorefresh nil)      ; Prevents aggressive constant centering
            (setq neo-theme 'icons)
            (buffer-face-mode)))



;; ibuffer-sidebar
;; --------------------------------------------------------------------------------
(use-package ibuffer-sidebar
  :straight
  (ibuffer-sidebar :type git :host github :repo "jojojames/ibuffer-sidebar")
  :ensure nil
  :commands (ibuffer-sidebar-toggle-sidebar)
  :config
  (require 'ibuffer-sidebar)
  (setq ibuffer-sidebar-use-custom-font t)
  (setq ibuffer-sidebar-face `(:family "0xProto Nerd Font Mono" :height 130)))


;; imenu-list
;;   this allows you to summarize the document
;;   imenu works well with code, not well with org-mode
;;   to auto-update, turn on imenu-list-minor-mode
;; ---------------------------------------------------------------------------
(use-package imenu-list
  :straight
  (imenu-list :type git :host github :repo "bmag/imenu-list")
  :config
  (setq imenu-list-position 'right)
  (setq imenu-list-size 35)
  (setq org-imenu-depth 10)
  ;; :hook
  ;; (prog-mode . imenu-list-minor-mode)
  ;;
  ;; TODO
  ;; - don't sort the imenu list
  )


;; ===========================================================================
;; snippet packages
;; ===========================================================================

;; yasnippet
;; ---------------------------------------------------------------------------
(use-package yasnippet
  ;; snippets
  :config
  ;; Personal snippet directory
  ;; 1. Use full path, symlinks does not seem to work
  ;; 2. Point to the top level directory
  (setq yas-snippet-dirs
	'("~/Config/dotEmacsV6/snippets"))
  (yas-global-mode 1)
  :bind
  ;; https://emacs.stackexchange.com/questions/66352/how-to-change-key-binding-for-yas-expand
  (:map yas-minor-mode-map
        ("C-\\". yas-expand)
        ([(tab)] . nil)
        ("TAB" . nil))
  )


;; ===========================================================================
;; windows
;; ===========================================================================

;; popper
;; ---------------------------------------------------------------------------
(use-package popper
  :ensure t ; or :straight t
  :bind (("C-`"   . popper-toggle)
         ("M-`"   . popper-cycle)
         ("C-M-`" . popper-toggle-type))
  :init
  (setq popper-reference-buffers
      '("^\\*eshell.*\\*$" eshell-mode ;eshell as a popup
        "^\\*shell.*\\*$"  shell-mode    ;shell as a popup
        "^\\*term.*\\*$"   term-mode     ;term as a popup
        "^\\*vterm.*\\*$"  vterm-mode    ;vterm as a popup
        "^\\*compilation.*\\*$" compilation-mode
      ))

  (popper-mode +1)
  (popper-echo-mode +1))


;; ace-windows
;; ---------------------------------------------------------------------------
(use-package ace-window
  ;; useful when there are multiple windows
  :ensure t
  :config
  (set-face-attribute 'aw-leading-char-face nil
                      :foreground "eceff4"
                      :background "#bf616a"
                      :weight 'bold
                      :height 3.0)
  )



;; ===========================================================================
;; Project handling
;; ===========================================================================
(use-package project
  :ensure nil ; Built-in package
  )


;; ===========================================================================
;; File handling
;; ===========================================================================
;; (use-package openwith
;;   :config
;;   (setq openwith-associations
;; 	'(
;; 	  ;;("\\.pdf\\'"  "evince -f" (file))
;; 	  ("\\.pdf\\'"  "mupdf -A 8 -r 300" (file))
;; 	  ;;("\\.pdf\\'"  "okular" (file))
;; 	  ("\\.epub\\'" "mupdf -A 8 -r 300" (file))
;; 	  ))
;;   (openwith-mode t))

;; auto refresh files
;; auto reload file if the file has been updated
;; https://stackoverflow.com/questions/1480572/how-to-have-emacs-auto-refresh-all-buffers-when-files-have-changed-on-disk
;; ---------------------------------------------------------------------------
(global-auto-revert-mode t)
(setq auto-revert-use-notify nil)

;; Automatically follow sumbolic links
;; My config files are all symlinks. This faciliates opening those files
;; ---------------------------------------------------------------------------
(setq vc-follow-symlinks t)


;; ===========================================================================
;; mark region
;; ===========================================================================

;; expand-region
;; ---------------------------------------------------------------------------
(use-package expand-region)

;; multiple cursors
;; be sure to press <RETURN> to end multiple-cursors
;; ---------------------------------------------------------------------------
(use-package multiple-cursors)

;; Set mark color to be more visible
;; ---------------------------------------------------------------------------
(setq akh-mark-color 'green)

(cond
 ((string= akh-mark-color 'red)
  (set-face-attribute 'region nil :background "#bf616a" :foreground "#000000"))

 ((string= akh-mark-color 'orange)
  (set-face-attribute 'region nil :background "#d08770" :foreground "#000000"))

 ((string= akh-mark-color 'yellow)
  (set-face-attribute 'region nil :background "#ebcb8b" :foreground "#000000"))

 ((string= akh-mark-color 'green)
  (set-face-attribute 'region nil :background "#a3be8c" :foreground "#000000"))

 ((string= akh-mark-color 'purple)
  (set-face-attribute 'region nil :background "#b48ead" :foreground "#000000"))
 )


;; Select set to over write
;; ---------------------------------------------------------------------------
(delete-selection-mode 1)



;; ===========================================================================
;; focused editing
;; ===========================================================================

;; olivetti-mode
;; ---------------------------------------------------------------------------
(use-package olivetti
  :straight
  (:host github :repo "rnkn/olivetti" :branch "master" :files ("*.el"))
  :config
  (setq olivetti-body-width 120)
  ;; todo
  ;; if any sidebars are open, close them first
  )


;; ===========================================================================
;; search
;; ===========================================================================

;; avy
;; ""jumping to visible text using a char-based decision tree""
;; ---------------------------------------------------------------------------
(use-package avy)


;; ripgrep
;; sudo port install ripgrep
;; ------------------------------------------------------------------------------
(use-package rg
  ;; emacs ripgrep interface
  :ensure t
  ;;:config
  ;; from protesilaus
  ;; https://www.youtube.com/watch?v=4qLD4oHOrlc
  ;; ..................................................
;;  (rg-define-search default
;;    :query ask
;;    :format regexp
;;    :dir (let ((vc (vc-root-dir)))
;;	   (if vc
;;	       vc
;;	     default-directory))
;;    :confirm prefix
;;    :flags ("--sortr=path")
;;    )
  )




;; ===========================================================================
;; Current line and line numbers
;; ===========================================================================

;; Set line numbers
;; ---------------------------------------------------------------------------
(setq display-line-numbers-width-start '5)
(setq display-line-numbers-type 'visual)
(setq display-line-numbers 'relative)

;; Make the current line number more apparent
;; - background color matches the "doom-pine" theme
;; ---------------------------------------------------------------------------
(set-face-attribute 'line-number-current-line nil
                    :foreground "#ECEFF4"
                    :background "#0c1501")






;; ===========================================================================
;; Customize cursor
;; ===========================================================================

;; Set cursor to bar
;; ---------------------------------------------------------------------------
(setq-default cursor-type 'bar) 
(set-cursor-color "#ff0000")

;; shut off cursor in non-select windows
(setq-default cursor-in-non-selected-windows nil)


;; ===========================================================================
;; scrolling
;; ===========================================================================
;; smooth scrolling
;;   this is only apparent with the scroll wheel
;; ---------------------------------------------------------------------------
(pixel-scroll-precision-mode t)



;; ===========================================================================
;; Electric pairs mode
;; ===========================================================================

;; Set electric pair mode
;; highlighted region can be surrounded by parenthesis
;;
;; @TODO
;;  - add hook for mode specific electric pairs
;;  - e.g., < > need not be paired in c-mode, but useful in HTML
;; ---------------------------------------------------------------------------
(electric-pair-mode 1)

;; http://xahlee.info/emacs/emacs/emacs_insert_brackets_by_pair.html
(setq electric-pair-pairs
      '(
        (?\" . ?\")
        (?\{ . ?\})
	(?\[ . ?\])
	(?\< . ?\>)
	))


;; ===========================================================================
;; which key mode
;; ===========================================================================
(setq-default which-key-idle-delay 0.1)
(which-key-mode 1)


;; ===========================================================================
;; repeat mode
;; ===========================================================================
(repeat-mode 1)

;; ============================================
;; no text on scratch page
;; ============================================
(setq initial-scratch-message "")
(setq initial-major-mode 'org-mode)


;; ============================================
;; Use Trash instead of rm 
;; ============================================
;; https://ashok-khanna.medium.com/introduction-to-dired-mode-91cecd3a06ff
;; - OSX:   success
;; - Linux: ???
;; ---------------------------------------------------------------------------
(cond
 ((eq system-type 'darwin)    (setq trash-directory "~/.Trash"))
 ((eq system-type 'gnu/linux) (setq trash-directory "~/.local/share/Trash/"))
 )

(setq delete-by-moving-to-trash t)





;; Set keys for Apple keyboard, for emacs in OS X
;; http://ergoemacs.org/emacs/emacs_hyper_super_keys.html
;; ------------------------------------------
(setq mac-command-modifier  'super)    ; make cmd key do super
(setq mac-option-modifier   'meta)     ; make opt key do meta
(setq mac-control-modifier  'control)  ;
(setq mac-function-modifier 'hyper)    ; make Fn key do hyper


(global-set-key (kbd "s-q")         #'save-buffers-kill-emacs)
(global-set-key (kbd "s-s")         #'save-some-buffers)

(global-set-key (kbd "s-o")         #'find-file)
(global-set-key (kbd "s-r")         #'consult-recent-file) ;; requires consult package

;; until I find a use for tabs in emacs, this is confusing
;; especially if you tab-new a sidebar pane
;;(global-set-key (kbd "s-t")         #'tab-new)

(global-set-key (kbd "s-w")         #'delete-frame)
(global-set-key (kbd "s-n")         #'make-frame-command)

(global-set-key (kbd "s--")         #'text-scale-decrease)
(global-set-key (kbd "s-=")         #'text-scale-increase)


(global-set-key (kbd "s-,")
                (lambda () (interactive)
                  (if user-init-file
                      (find-file user-init-file)
                    (message "Session did not include a user-init-file")
                    )))


;; function to toggle both
;; ---------------------------------------------------------------------------
(defun sidebar-toggle ()
  "Toggle both 'neotree' and `ibuffer-sidebar'."
  (interactive)
  (neotree-toggle)
  ;;(ibuffer-sidebar-toggle-sidebar)
  )

;; Search the buffer
;; CAPSLOCK (hold) - s avy-goto-char-time
;; CAPSLOCK (tap ) - s consult-line
;; --------------------------------------------------------------------------------
(global-set-key (kbd "C-s") #'avy-goto-char-timer)
(global-set-key (kbd "M-s") #'consult-line)


;; M-s keys
;; --------------------------------------------------------------------------------

;; ace window
;; --------------------------------------------------------------------------------
(global-set-key (kbd "M-s-w") #'ace-window)

;; dired
;; --------------------------------------------------------------------------------
(global-set-key (kbd "M-s-d") #'dired-jump)

;; ibuffer
;; --------------------------------------------------------------------------------
(global-set-key (kbd "M-s-b") #'ibuffer)


;; M-s-x map
;; --------------------------------------------------------------------------------
(define-prefix-command 'meta-super-x-map)
(global-set-key (kbd "M-s-x") 'meta-super-x-map)

(define-key meta-super-x-map (kbd "s") #'sidebar-toggle)
(define-key meta-super-x-map (kbd "i") #'imenu-list)

;; the function opens the terminal with asking which shell to use
(define-key meta-super-x-map (kbd "t")
            (lambda ()
              (interactive)
              (term shell-file-name)))



;; marking functions
(defun akh-mark-line-move-to-end ()
  "mark a line and move the point to the end"
  (interactive)
  (let ((start (line-beginning-position)))
    (end-of-line)
    (set-mark start))
  )

(defun akh-mark-line-move-to-begin ()
  "mark a line and move the point to the beginning of line"
  (interactive)
  (let ((end (line-end-position)))
    (beginning-of-line)
    (set-mark end))
  )



;; M-s-SPC map
;; regions
;; @TODO: expand region might be good in repeat mode
;; --------------------------------------------------------------------------------
(define-prefix-command 'meta-super-spc-map)
(global-set-key (kbd "M-s-SPC") 'meta-super-spc-map)

(define-key meta-super-spc-map (kbd "SPC")     #'er/expand-region)
(define-key meta-super-spc-map (kbd "M-s-SPC") #'er/expand-region)  ;; fuzzify

(define-key meta-super-spc-map (kbd "p") #'er/mark-inside-pairs)
(define-key meta-super-spc-map (kbd "P") #'er/mark-outside-pairs)
(define-key meta-super-spc-map (kbd "q") #'er/mark-inside-quotes)
(define-key meta-super-spc-map (kbd "Q") #'er/mark-outside-quotes)
(define-key meta-super-spc-map (kbd ";") #'er/mark-comment)
(define-key meta-super-spc-map (kbd "c") #'er/mark-org-code-block)

(define-key meta-super-spc-map (kbd "l") #'akh-mark-line-move-to-end)
(define-key meta-super-spc-map (kbd "L") #'akh-mark-line-move-to-begin)

(define-key meta-super-spc-map (kbd "*") #'mc/mark-all-dwim)
(define-key meta-super-spc-map (kbd "r") #'mc/mark-all-in-region)

;; jump
;; --------------------------------------------------------------------------------
(define-prefix-command 'meta-super-j-map)
(global-set-key (kbd "M-s-j") 'meta-super-j-map)

(define-key meta-super-j-map (kbd "i") #'consult-imenu)
(define-key meta-super-j-map (kbd "l") #'goto-line)



;; remapping standard keys
;; ----------------------------------------------------------------------
(global-set-key (kbd "C-x C-b") #'ibuffer)


;; windows separator
(setq-default window-divider-default-right-width 2)
(setq-default window-divider-default-bottom-width 2)
(window-divider-mode t)

;;(org-babel-load-file (expand-file-name "~/Config/dotEmacsV6/babel/prog-mode.org"))
;;(org-babel-load-file (expand-file-name "~/Config/dotEmacsV6/babel/prog-python-mode.org"))

;; in c mode

(org-babel-load-file (expand-file-name "~/Config/dotEmacsV6/babel/prog-mode.org"))
(global-set-key (kbd "S-<f5>") #'compile)
;;(global-set-key (kbd "<f5>")   #'flycheck-list-errors)
(global-set-key (kbd "<f5>")   #'lsp-ui-flycheck-list) ;; on the fly!
;; need to map this
;; lsp-ui-imenu 
;; imenu-list (this might be simpler)

;; match formatting tool 
(setq-default indent-tabs-mode nil)
(setq-default tab-width 4)
(setq indent-line-function 'insert-tab)


;; ===========================================================================
;; note taking
;; ===========================================================================

;; pdf-tool
;; 1. be sure to run M-x pdf-tools-install
;; 2. if the pdf doesn't render, M-x pdf-view-mode
;; --------------------------------------------------------------------------------
(use-package pdf-tools :ensure t)
(add-to-list 'auto-mode-alist '("\\.pdf\\'" . pdf-view-mode))
(add-hook 'pdf-view-mode-hook (lambda () (display-line-numbers-mode 0)))

(use-package org-noter)

(custom-set-variables
 ;; custom-set-variables was added by Custom.
 ;; If you edit it by hand, you could mess it up, so be careful.
 ;; Your init file should contain only one such instance.
 ;; If there is more than one, they won't work right.
 '(ede-project-directories
   '("/home/alex/Source/c-matrices" "/home/alex/Source/c-org-mode-tangle")))
(custom-set-faces
 ;; custom-set-faces was added by Custom.
 ;; If you edit it by hand, you could mess it up, so be careful.
 ;; Your init file should contain only one such instance.
 ;; If there is more than one, they won't work right.
 '(font-lock-comment-face ((t (:foreground "light gray")))))
