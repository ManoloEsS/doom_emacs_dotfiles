;;; $DOOMDIR/config.el -*- lexical-binding: t; -*-

;; Place your private configuration here! Remember, you do not need to run 'doom
;; sync' after modifying this file!


;; Some functionality uses this to identify you, e.g. GPG configuration, email
;; clients, file templates and snippets. It is optional.
;; (setq user-full-name "John Doe"
;;       user-mail-address "john@doe.com")

;; Doom exposes five (optional) variables for controlling fonts in Doom:
;;
;; - `doom-font' -- the primary font to use
;; - `doom-variable-pitch-font' -- a non-monospace font (where applicable)
;; - `doom-big-font' -- used for `doom-big-font-mode'; use this for
;;   presentations or streaming.
;; - `doom-symbol-font' -- for symbols
;; - `doom-serif-font' -- for the `fixed-pitch-serif' face
;;
;; See 'C-h v doom-font' for documentation and more examples of what they
;; accept. For example:
;;
;;(setq doom-font (font-spec :family "Fira Code" :size 12 :weight 'semi-light)
;;      doom-variable-pitch-font (font-spec :family "Fira Sans" :size 13))
(setq doom-font
      (font-spec :family "JetBrainsMono Nerd Font Mono"
                 :size 14.0
                 :weight 'regular))
;;
;; If you or Emacs can't find your font, use 'M-x describe-font' to look them
;; up, `M-x eval-region' to execute elisp code, and 'M-x doom/reload-font' to
;; refresh your font settings. If Emacs still can't find your font, it likely
;; wasn't installed correctly. Font issues are rarely Doom issues!

;; There are two ways to load a theme. Both assume the theme is installed and
;; available. You can either set `doom-theme' or manually load a theme with the
;; `load-theme' function. This is the default:
(setq doom-theme 'tokyo-night-storm)
;; Specify both a dark and light theme, like so and Doom will choose which one
;; to load based on your system light/dark setting:
;;
;;   (setq doom-theme '(doom-one   . doom-one-light))   ; (DARK . LIGHT)
;;
;; If you want more pro-active theme switching based on OS light/dark mode, look
;; up the `auto-dark' package.

;; This determines the style of line numbers in effect. If set to `nil', line
;; numbers are disabled. For relative line numbers, set this to `relative'.
(setq display-line-numbers-type 'relative)

;; If you use `org' and don't want your org files in the default location below,
;; change `org-directory'. It must be set before org loads!
(setq org-directory "~/org/")


;; Whenever you reconfigure a package, make sure to wrap your config in an
;; `with-eval-after-load' block, otherwise Doom's defaults may override your
;; settings. E.g.
;;
;;   (with-eval-after-load 'PACKAGE
;;     (setq x y))
;;
;; The exceptions to this rule:
;;
;;   - Setting file/directory variables (like `org-directory')
;;   - Setting variables which explicitly tell you to set them before their
;;     package is loaded (see 'C-h v VARIABLE' to look them up).
;;   - Setting doom variables (which start with 'doom-' or '+').
;;
;; Here are some additional functions/macros that will help you configure Doom.
;;
;; - `load!' for loading external *.el files relative to this one
;; - `add-load-path!' for adding directories to the `load-path', relative to
;;   this file. Emacs searches the `load-path' when you load packages with
;;   `require' or `use-package'.
;; - `map!' for binding new keys
;;
;; To get information about any of these functions/macros, move the cursor over
;; the highlighted symbol at press 'K' (non-evil users must press 'C-c c k').
;; This will open documentation for it, including demos of how they are used.
;; Alternatively, use `C-h o' to look up a symbol (functions, variables, faces,
;; etc).
;;
;; You can also try 'gd' (or 'C-c c d') to jump to their definition and see how
;; they are implemented.
;;
;; Transparency settings
;; Disabled for snappiness: blending every redraw is costly on pgtk/Wayland.
;; (set-frame-parameter nil 'alpha-background 95)
;; (add-to-list 'default-frame-alist '(alpha-background . 95))

;; Transparency in terminal client
(defun my/terminal-transparency (&optional frame)
  (with-selected-frame (or frame (selected-frame))
    (unless (display-graphic-p)
      (set-face-background 'default "unspecified-bg" (selected-frame))
      (when (facep 'solaire-default-face)
        (set-face-background 'solaire-default-face
                             "unspecified-bg"
                             (selected-frame))))))

(add-hook 'doom-load-theme-hook #'my/terminal-transparency)
(add-hook 'after-make-frame-functions #'my/terminal-transparency)
;;

;; drag-stuff (like Doom's non-evil default, wired up for evil):
;; M-j/M-k drag the line or selection down/up; M-h/M-l drag the word or
;; selection left/right. Counts work, e.g. 3 M-j.
(use-package! drag-stuff
  :defer t
  :init
  (map! :nv "M-j"       #'drag-stuff-down
        :nv "M-k"       #'drag-stuff-up
        :nv "M-h"       #'drag-stuff-left
        :nv "M-l"       #'drag-stuff-right
        "<M-up>"    #'drag-stuff-up
        "<M-down>"  #'drag-stuff-down
        "<M-left>"  #'drag-stuff-left
        "<M-right>" #'drag-stuff-right))

;; Go: go-ts-mode defaults to 8, which Doom copies into tab-width. Show Go's
;; tab indentation 4 wide (files still use real tabs, as gofmt expects).
(setq go-ts-mode-indent-offset 4)

;; Reload buffers when their files change on disk, even while they are
;; visible (Doom otherwise only reverts on buffer switch or frame focus).
;; Buffers with unsaved edits are never reverted.
(global-auto-revert-mode 1)
(setq auto-revert-verbose nil
      ;; Also watch files opened over TRAMP (/ssh:host:...), so a buffer on
      ;; one PC picks up saves made from the other.
      auto-revert-remote-files t)

;; Autosave: write every modified file buffer to disk when Emacs loses focus
;; (you switch to another window) and after 30 s without typing (you walked
;; away), so whichever PC opens a file next (directly or over TRAMP) gets the
;; latest text. Autosaves skip format-on-save; :w still formats. A buffer
;; whose file was changed elsewhere since it was read is left alone, so
;; Emacs asks before anything is overwritten.
(defun my/autosave-file-buffers ()
  (dolist (buf (buffer-list))
    (with-current-buffer buf
      (when (and buffer-file-name
                 (buffer-modified-p)
                 (not buffer-read-only)
                 (not (buffer-base-buffer))
                 (verify-visited-file-modtime buf))
        (let ((after-save-hook
               (seq-remove (lambda (fn)
                             (and (symbolp fn)
                                  (string-match-p "apheleia" (symbol-name fn))))
                           after-save-hook))
              (save-silently t)
              (inhibit-message t))
          (with-demoted-errors "Autosave failed: %S"
            (basic-save-buffer)))))))
(run-with-idle-timer 30 t #'my/autosave-file-buffers)

(defun my/autosave-on-focus-out ()
  (unless (seq-some (lambda (frame) (eq (frame-focus-state frame) t))
                    (frame-list))
    (my/autosave-file-buffers)))
(add-function :after after-focus-change-function #'my/autosave-on-focus-out)

;; Projects: list every repo under ~/Projects/github.com/ManoloEsS in SPC p p,
;; not only the ones already opened in Emacs. One level deep; repos elsewhere
;; are added the first time a file in them is opened.
(setq projectile-project-search-path '(("~/Projects/github.com/ManoloEsS/" . 1)))

;; Neovim habits: new splits open to the right and below (splitright,
;; splitbelow), and C-h/j/k/l move between windows in normal mode. Help is
;; still on SPC h.
(setq evil-split-window-below t
      evil-vsplit-window-right t)
(map! :n "C-h" #'evil-window-left
      :n "C-j" #'evil-window-down
      :n "C-k" #'evil-window-up
      :n "C-l" #'evil-window-right)
