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

;; Org notes live in ~/org on the desktop (Tailscale name `casa'). Other
;; machines open that same folder over TRAMP instead of keeping their own
;; copy: on the laptop, create $DOOMDIR/local.el (git-ignored) containing
;;
;;   (setq my/org-remote-host "casa")
;;
;; Without local.el, org-directory is the local ~/org. Must be set before
;; org loads.
(defvar my/org-remote-host nil
  "SSH host whose ~/org/ is used as `org-directory', or nil for local ~/org/.")
(load! "local" doom-user-dir t)
(setq org-directory
      (if my/org-remote-host
          (format "/ssh:%s:~/org/" my/org-remote-host)
        "~/org/"))

(defun my/dev-journal-goto-topic ()
  "Move to a topic heading under today's date in the journal, creating it if needed.
Prompts for the topic, offering the topics already filed today.  Matching is
case-insensitive, so \"Odin\" files under an existing \"odin\" heading."
  (org-datetree-find-date-create (calendar-current-date))
  (let ((topic-level (org-get-valid-level (org-outline-level) 1))
        (day-end (save-excursion (org-end-of-subtree t t) (point)))
        topics)
    ;; Collect today's topic headings (direct children of the day heading).
    ;; Skip headings that start with a timestamp: those are plain entries.
    (save-excursion
      (while (and (outline-next-heading) (< (point) day-end))
        (let ((heading (org-get-heading t t t t)))
          (when (and (= (org-outline-level) topic-level)
                     (not (string-prefix-p "[" heading)))
            (push (cons heading (point)) topics)))))
    (let* ((topic (string-trim
                   (completing-read "Topic: " (reverse (mapcar #'car topics)))))
           (match (assoc-string topic topics t)))
      (if match
          (goto-char (cdr match))
        ;; New topic: add it as the last heading of today.
        (goto-char day-end)
        (unless (bolp) (insert "\n"))
        (insert (make-string topic-level ?*) " " topic "\n")
        (forward-line -1)))))

;; Org quality of life.
(after! org
  (setq org-log-done 'time               ; stamp CLOSED: [date] when a task is done
        org-log-into-drawer t            ; keep state-change notes in a :LOGBOOK: drawer
        org-hide-emphasis-markers t      ; show *bold* as bold, without the stars
        org-startup-folded 'show2levels) ; open files showing the top two heading levels

  ;; SPC X d: dev journal, like the old Neovim template. Asks for a topic and
  ;; files a timestamped entry under that topic, under today's date in
  ;; journal.org. Everything is oldest first: new entries go at the end of
  ;; their topic, new topics at the end of the day, new days at the bottom.
  (add-to-list 'org-capture-templates
               '("d" "Dev journal" entry
                 (file+function +org-capture-journal-file my/dev-journal-goto-topic)
                 "* %U %?")
               t))

(after! org-agenda
  (setq org-agenda-skip-scheduled-if-done t ; hide finished tasks from the agenda
        org-agenda-skip-deadline-if-done t
        org-agenda-start-with-log-mode t))  ; also list what was done/clocked today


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

;; gopls (through eglot): format with gofumpt (stricter gofmt) and report
;; staticcheck plus extra analyzers: nil dereferences, unused parameters,
;; writes and variables. `shadow' is left off: it flags every
;; `if err := ...' inside a function that already has an err.
(after! eglot
  (setq-default eglot-workspace-configuration
                (plist-put (default-value 'eglot-workspace-configuration)
                           :gopls '(:gofumpt t
                                    :staticcheck t
                                    :analyses (:nilness t
                                               :unusedparams t
                                               :unusedwrite t
                                               :unusedvariable t)))))

;; Go: format on save through gopls, so the gofumpt setting above applies
;; (Doom's format module, without +lsp, would run plain gofmt). Other
;; languages keep their formatters.
(setq-hook! 'go-ts-mode-hook +format-with 'lsp)

;; Go: add missing and drop unused imports on every save, autosaves included.
;; Quiet when there is nothing to change or gopls isn't attached yet.
(defun my/go-organize-imports ()
  (when (and (fboundp 'eglot-managed-p) (eglot-managed-p))
    (ignore-errors
      (eglot-code-action-organize-imports (point-min) (point-max)))))
(add-hook! 'go-ts-mode-hook
  (add-hook 'before-save-hook #'my/go-organize-imports nil t))

;; YAML: no format on save. prettier would restyle the Ansible playbooks'
;; quoting and spacing; yaml-language-server still flags broken YAML.
(setq-hook! '(yaml-mode-hook yaml-ts-mode-hook) +format-inhibit t)

;; Reload buffers when their files change on disk, even while they are
;; visible (Doom otherwise only reverts on buffer switch or frame focus).
;; Buffers with unsaved edits are never reverted.
;; Local files are watched through inotify, which costs nothing while idle.
(global-auto-revert-mode 1)
(setq auto-revert-verbose nil)

;; TRAMP: also look for programs in mise's shims on the remote host, so
;; ripgrep (SPC n s, SPC s p) works on the laptop over /ssh:casa:. mise puts
;; the shims on PATH from ~/.bashrc, which TRAMP's shell never reads, so
;; `tramp-own-remote-path' would not find them; the path is a remote one.
(after! tramp
  (add-to-list 'tramp-remote-path "/var/home/manoloess/.local/share/mise/shims"))

;; TRAMP over ssh: start remote programs directly ("direct async"). Doom only
;; does this for scp; dirvish's file preview needs it ("File preview is not
;; supported in this connection") and it makes remote ripgrep faster. Doom
;; already turns it back off for eglot/lsp.
(after! files-x
  (connection-local-set-profile-variables
   'remote-direct-async-process
   '((tramp-direct-async-process . t)))
  (connection-local-set-profiles
   '(:application tramp :protocol "ssh")
   'remote-direct-async-process))

;; Direct async passes the whole command line to ssh, and TRAMP refuses
;; commands longer than the remote's PIPE_BUF (4096 bytes) with "Command too
;; long". Majutsu's `jj log' template is longer than that, so its log stayed
;; empty over TRAMP. Long commands take TRAMP's normal async path instead,
;; which sends them through a heredoc and has no such limit.
(defun my/tramp-direct-async-short-command-p (orig &rest args)
  (and (apply orig args)
       (let* ((plist (if (keywordp (car args)) args (car args)))
              (command (plist-get plist :command)))
         (< (length (string-join command " ")) 2000))))
(advice-add 'tramp-direct-async-process-p :around
            #'my/tramp-direct-async-short-command-p)

;; TRAMP's default remote environment sets LC_CTYPE='' for its own shell. With
;; direct async it reaches programs such as Ghostel's remote bash literally, so
;; bash warns "setlocale: LC_CTYPE: cannot change locale". Use a real UTF-8
;; locale instead (C.UTF-8 exists on every current glibc system).
(after! tramp
  (setq tramp-remote-process-environment
        (cons "LC_CTYPE=C.UTF-8"
              (seq-remove (lambda (e) (string-prefix-p "LC_CTYPE=" e))
                          tramp-remote-process-environment))))

;; Format on save for files opened over TRAMP. Apheleia skips remote files by
;; default (`apheleia-remote-algorithm' is `cancel'). Its `remote' option
;; works but is slow: it blocks Emacs while it copies temp files over and runs
;; the formatter and `diff' on the remote host, several round trips per save.
;; Instead, remote buffers managed by eglot format through their language
;; server (already running on the remote host and reading that project's
;; config, e.g. odinfmt.json): one request over the open connection. The
;; `local' setting here only makes Apheleia's own diff step run locally.
;; Other remote buffers keep the default and are not formatted.
(defun my/format-remote-with-lsp-h ()
  (when (and (file-remote-p default-directory)
             (bound-and-true-p eglot--managed-mode)
             (eglot-server-capable :documentFormattingProvider)
             (fboundp '+format-with-lsp-mode))
    (setq-local apheleia-remote-algorithm 'local)
    (+format-with-lsp-mode +1)))
(add-hook 'eglot-managed-mode-hook #'my/format-remote-with-lsp-h)

;; Files opened over TRAMP (/ssh:host:...): auto-revert's own remote polling
;; stays off (it checks every remote buffer, even while typing). Instead a
;; remote buffer is checked when you switch to it, when Emacs gains focus,
;; and, if it is on screen, every 2 s once Emacs has been idle for 1 s, so
;; edits made on the other PC (e.g. by Claude) show up live.
;; Remote dired buffers get the same treatment: they are re-listed when the
;; directory's modification time changes (a file created, deleted or renamed).
;; The check skips TRAMP's file-attribute cache (Doom keeps it for 60 s), or a
;; listing could stay stale for up to a minute.
(defun my/revert-if-stale-remote (&optional buf)
  (with-current-buffer (or buf (current-buffer))
    (cond
     ((and buffer-file-name
           (file-remote-p buffer-file-name)
           (not (buffer-modified-p))
           (not (verify-visited-file-modtime))
           (file-exists-p buffer-file-name))
      (with-demoted-errors "Reverting remote buffer failed: %S"
        (revert-buffer :ignore-auto :noconfirm :preserve-modes)))
     ((and (derived-mode-p 'dired-mode)
           (file-remote-p default-directory)
           (let ((remote-file-name-inhibit-cache t))
             (dired-buffer-stale-p)))
      (with-demoted-errors "Reverting remote dired buffer failed: %S"
        (revert-buffer))))))
(add-hook 'doom-switch-buffer-hook #'my/revert-if-stale-remote)

(defun my/visible-buffers ()
  (delete-dups (mapcar #'window-buffer (window-list-1 nil 'nomini 'visible))))

;; Live check of on-screen remote buffers (files and dired). Skips buffers
;; whose SSH connection is down (a timer must never reconnect or prompt), and
;; stays silent if TRAMP is busy; the next tick tries again.
(defun my/poll-visible-remote-buffers ()
  (when (and (> (float-time (or (current-idle-time) 0)) 1)
             (not (active-minibuffer-window)))
    (dolist (buf (my/visible-buffers))
      (let ((file (or (buffer-file-name buf)
                      (with-current-buffer buf
                        (and (derived-mode-p 'dired-mode) default-directory)))))
        (when (and file (file-remote-p file nil t))
          (condition-case nil
              (let ((remote-file-name-inhibit-cache t)
                    (inhibit-message t))
                (my/revert-if-stale-remote buf))
            (error nil)))))))
(run-at-time 2 2 #'my/poll-visible-remote-buffers)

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

;; Focus out of every Emacs frame: save. Focus back in: refresh visible
;; remote buffers.
(defun my/on-focus-change ()
  (if (seq-some (lambda (frame) (eq (frame-focus-state frame) t))
                (frame-list))
      (mapc #'my/revert-if-stale-remote (my/visible-buffers))
    (my/autosave-file-buffers)))
(add-function :after after-focus-change-function #'my/on-focus-change)

;; Projects: list every repo under ~/Projects/github.com/ManoloEsS in SPC p p,
;; not only the ones already opened in Emacs. One level deep; repos elsewhere
;; are added the first time a file in them is opened.
(setq projectile-project-search-path '(("~/Projects/github.com/ManoloEsS/" . 1)))

;; jj (and Majutsu) change files outside Emacs, which a cached file list never
;; sees, so SPC SPC goes stale. List files fresh each time; fd keeps it fast.
(setq projectile-enable-caching nil)

;; Neovim habits: new splits open to the right and below (splitright,
;; splitbelow), and C-h/j/k/l move between windows in normal mode. Help is
;; still on SPC h.
(setq evil-split-window-below t
      evil-vsplit-window-right t)
(map! :n "C-h" #'evil-window-left
      :n "C-j" #'evil-window-down
      :n "C-k" #'evil-window-up
      :n "C-l" #'evil-window-right)

;; Dirvish: `a' adds a file in the directory at point, like the Snacks
;; explorer in Neovim. End the name with / to make a directory instead.
;; Missing parent directories are created too (a/b/c.odin works).
(defun my/dired-create (name)
  (interactive
   (list (read-file-name "Create (end with / for a directory): "
                         (dired-current-directory))))
  (if (directory-name-p name)
      (make-directory name t)
    (make-directory (file-name-directory name) t)
    (write-region "" nil name nil 'silent nil 'excl))
  (revert-buffer)
  (dired-goto-file (directory-file-name (expand-file-name name))))

(map! :after dirvish
      :map dirvish-mode-map
      :n "a" #'my/dired-create)

;; Dirvish for local directories, plain dired for remote ones: over TRAMP,
;; Dirvish sometimes crashes Emacs. Plain buffers skip Dirvish completely: no
;; previews, no icons, no background processes. SPC e d (`my/plain-dired')
;; opens a local directory that way too, and its subdirectories stay plain.
(defvar-local my/plain-dired-p nil
  "Non-nil in dired buffers that Dirvish must leave alone.")
(put 'my/plain-dired-p 'permanent-local t)

(defvar my/plain-dired-force nil
  "Let-bound to t to make `dired-noselect' skip Dirvish.")

(defun my/plain-dired-wanted-p (dir)
  "Non-nil if DIR should open in plain dired instead of Dirvish."
  (or my/plain-dired-force
      (file-remote-p (or (car-safe dir) dir default-directory))
      ;; Stay plain below a local plain buffer, but not when going from a
      ;; remote directory back to a local one.
      (and my/plain-dired-p (not (file-remote-p default-directory)))))

(defun my/plain-dired-noselect-a (orig dired-fn dir &optional flags &rest args)
  "Around `dirvish-dired-noselect-a': use DIRED-FN directly for plain dired."
  (if (not (my/plain-dired-wanted-p dir))
      (apply orig dired-fn dir flags args)
    ;; Offer only plain buffers for reuse, never a Dirvish one.
    (let ((buffer
           (let ((dired-buffers
                  (cl-loop for b in (buffer-list)
                           when (buffer-local-value 'my/plain-dired-p b)
                           collect (cons (expand-file-name
                                          (buffer-local-value 'default-directory b))
                                         b))))
             (funcall dired-fn dir flags))))
      (when buffer                      ; nil if `ls' failed
        (with-current-buffer buffer
          (setq my/plain-dired-p t)
          ;; Register it, so copies and renames refresh it too.
          (unless (rassq buffer dired-buffers)
            (push (cons (expand-file-name default-directory) buffer)
                  dired-buffers))))
      buffer)))

(defun my/plain-dired-skip-a (orig &rest args)
  "Around advice: do not run ORIG in plain dired buffers."
  (unless my/plain-dired-p (apply orig args)))

(defun my/plain-dired-find-marked-a (orig &optional noselect)
  "Around `dirvish-find-marked-files-a', which does nothing without a session."
  (if (not my/plain-dired-p)
      (funcall orig noselect)
    (require 'dired-x)
    (dired-simultaneous-find-file
     (dired-get-marked-files nil nil nil nil t) noselect)))

(defun my/plain-dired-open-a (orig &optional path)
  "Around Dirvish's own commands: open a remote PATH in plain dired instead."
  (let ((dir (or path default-directory)))
    (if (file-remote-p dir) (my/plain-dired dir) (funcall orig path))))

(defun my/plain-dired-find-entry-a (orig find-fn entry)
  "Around `dirvish--find-entry': leave Dirvish when ENTRY is a remote directory."
  (if (and (file-remote-p entry) (dirvish-curr) (file-directory-p entry))
      (my/plain-dired entry)
    (funcall orig find-fn entry)))

(after! dirvish
  (advice-add 'dirvish--find-entry :around #'my/plain-dired-find-entry-a))
(advice-add 'dirvish-dired-noselect-a :around #'my/plain-dired-noselect-a)
(advice-add 'dirvish-find-marked-files-a :around #'my/plain-dired-find-marked-a)
(dolist (fn '(dirvish dirvish-dwim dirvish-side--new))
  (advice-add fn :around #'my/plain-dired-open-a))
(dolist (fn '(dirvish--setup-dired      ; also runs when leaving wdired
              dirvish-insert-subdir-a
              dirvish-wdired-enter-a))
  (advice-add fn :around #'my/plain-dired-skip-a))

(defun my/plain-dired (dir)
  "Open DIR in plain dired, without Dirvish.
DIR is the current directory; with a prefix argument, ask for it."
  (interactive
   (list (if current-prefix-arg
             (read-directory-name "Dired (plain): ")
           default-directory)))
  (require 'dirvish)
  (let ((dir (expand-file-name dir))
        (file buffer-file-name))
    ;; Dirvish windows are dedicated: close the session before reusing one.
    (when (dirvish-curr) (dirvish-quit))
    (let ((my/plain-dired-force t))
      (dired dir))
    (when (and file my/plain-dired-p) (dired-goto-file file))))

;; SPC e: file explorer. In remote directories these all open plain dired.
;;   SPC e e  full-window dirvish in the current file's directory
;;   SPC e s  toggle the dirvish sidebar at the project root
;;   SPC e d  plain dired in the current file's directory;
;;            SPC u SPC e d asks for the directory
(map! :leader
      (:prefix-map ("e" . "explorer")
       :desc "Dirvish (full window)" "e" #'dirvish
       :desc "Dirvish sidebar"       "s" #'dirvish-side
       :desc "Dired (plain)"         "d" #'my/plain-dired))

;; Deleting in dired/dirvish moves files to the system trash instead of
;; removing them for good.
(setq delete-by-moving-to-trash t)

;; Majutsu (jj): open the jj log with SPC g j
(map! :leader
      (:prefix "g"
       :desc "Majutsu (jj)" "j" #'majutsu))

;; Workaround: evil-snipe renamed `turn-off-evil-snipe-mode' and
;; `turn-off-evil-snipe-override-mode' to `evil-snipe-turn-off-mode' and
;; `evil-snipe-turn-off-override-mode' without aliases, but Majutsu's Evil
;; integration still hooks the old names. Remove once Majutsu is updated.
(after! evil-snipe
  (unless (fboundp 'turn-off-evil-snipe-mode)
    (defalias 'turn-off-evil-snipe-mode #'evil-snipe-turn-off-mode))
  (unless (fboundp 'turn-off-evil-snipe-override-mode)
    (defalias 'turn-off-evil-snipe-override-mode
      #'evil-snipe-turn-off-override-mode)))

;; Majutsu: when quitting with q, restore the window layout from before
;; Majutsu opened, so its split doesn't stay behind showing a duplicate.
(after! majutsu
  ;; Open the log full-frame (like Doom's Magit).
  (setq majutsu-display-buffer-function #'majutsu-display-buffer-fullframe-log-v1
        majutsu-bury-buffer-function #'majutsu-restore-window-configuration))

;; Majutsu's Evil integration leaves q as plain `quit-window' in the log and
;; other Majutsu buffers, which skips `majutsu-bury-buffer-function'.
(map! :after majutsu-mode
      :map majutsu-mode-map
      :n "q" #'majutsu-mode-bury-buffer)
(map! :after majutsu-log
      :map majutsu-log-mode-map
      :n "q" #'majutsu-mode-bury-buffer)
