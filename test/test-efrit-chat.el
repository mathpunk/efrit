;;; test-efrit-chat.el --- Tests for efrit-chat.el -*- lexical-binding: t; -*-

;;; Commentary:
;; Unit tests for chat interface helpers.
;; Validates that model name resolution returns a string, not a symbol.
;;
;; Bug context: efrit-chat and efrit-chat-clear contained inline expressions
;;   (or efrit-model (require 'efrit-config) efrit-default-model)
;; where (require 'efrit-config) returns the truthy symbol `efrit-config',
;; short-circuiting the `or' and never reaching efrit-default-model.
;; The fix replaces these with calls to efrit--get-active-model.

;;; Code:

(require 'ert)

;; Add load paths — use load-file-name when available, fall back to default-directory
(let ((base (or (and load-file-name (file-name-directory load-file-name))
                default-directory)))
  (add-to-list 'load-path (expand-file-name "../lisp" base))
  (add-to-list 'load-path (expand-file-name "../lisp/core" base))
  (add-to-list 'load-path (expand-file-name "../lisp/support" base))
  (add-to-list 'load-path (expand-file-name "../lisp/interfaces" base)))

;; Disable auto-init during testing
(setq efrit-auto-initialize nil)
(require 'efrit-config)
(require 'efrit-chat)

;;; Model Resolution Tests

(ert-deftest test-chat-get-active-model-returns-string ()
  "Test that `efrit--get-active-model' returns a string.
When efrit-model is nil, this should fall back to efrit-default-model
(a string), not to the symbol `efrit-config'."
  (let ((efrit-model nil))
    (should (stringp (efrit--get-active-model)))))

(ert-deftest test-chat-get-active-model-uses-override ()
  "Test that efrit-model overrides the default when set."
  (let ((efrit-model "claude-sonnet-4-20250514"))
    (should (equal (efrit--get-active-model) "claude-sonnet-4-20250514"))))

(ert-deftest test-chat-get-active-model-uses-default ()
  "Test that the default model is used when efrit-model is nil."
  (let ((efrit-model nil))
    (should (equal (efrit--get-active-model) efrit-default-model))))

(ert-deftest test-chat-no-inline-model-resolution ()
  "Test that efrit-chat.el uses efrit--get-active-model, not inline (or ...).
The inline pattern `(or efrit-model (require ...) efrit-default-model)'
is buggy because `require' returns a truthy symbol, short-circuiting
the `or' and never reaching `efrit-default-model'.

This test reads the source file and checks that no inline (or ...)
model resolution patterns remain — they should all call
efrit--get-active-model instead."
  (let* ((chat-file (symbol-file 'efrit-chat 'provide))
         (source (with-temp-buffer
                   (insert-file-contents chat-file)
                   (buffer-string))))
    ;; The buggy pattern: (or efrit-model (require 'efrit-config) efrit-default-model)
    ;; should not appear anywhere in the source
    (should-not (string-match-p "(or efrit-model.*(require" source))))

(provide 'test-efrit-chat)
;;; test-efrit-chat.el ends here
