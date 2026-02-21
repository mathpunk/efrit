;;; test-efrit-do-async-loop.el --- Tests for efrit-do-async-loop.el -*- lexical-binding: t; -*-

;;; Commentary:
;; Structural tests for the async agentic execution loop.
;; Validates that both defuns are defined at load time — catches the
;; nested-defun bug where efrit-do-async--execute-single-tool was
;; accidentally nested inside efrit-do-async--execute-tools due to a
;; misplaced closing paren.  A nested defun only executes when the
;; outer function is called, so it won't be fboundp after require.

;;; Code:

(require 'ert)

;; Add load paths
(let ((base (or (and load-file-name (file-name-directory load-file-name))
                default-directory)))
  (add-to-list 'load-path (expand-file-name "../lisp" base))
  (add-to-list 'load-path (expand-file-name "../lisp/core" base))
  (add-to-list 'load-path (expand-file-name "../lisp/support" base))
  (add-to-list 'load-path (expand-file-name "../lisp/interfaces" base)))

;; Disable auto-init during testing
(setq efrit-auto-initialize nil)
(require 'efrit-do-async-loop)

;;; Load-time Definition Tests

(ert-deftest test-do-async-execute-tools-defined ()
  "Test that efrit-do-async--execute-tools is defined at load time."
  (should (fboundp 'efrit-do-async--execute-tools)))

(ert-deftest test-do-async-execute-single-tool-defined ()
  "Test that efrit-do-async--execute-single-tool is defined at load time.
If this function is accidentally nested inside another defun (due to
mismatched parens), it won't be defined until the outer function runs."
  (should (fboundp 'efrit-do-async--execute-single-tool)))

(provide 'test-efrit-do-async-loop)
;;; test-efrit-do-async-loop.el ends here
