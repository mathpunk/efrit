;;; test-efrit-spinner.el --- Tests for efrit-spinner.el -*- lexical-binding: t; -*-

;;; Commentary:
;; Unit tests for spinner animation support.
;; Validates that spinner frames are stored as a vector (required by `aref').

;;; Code:

(require 'ert)

;; Add load paths
(add-to-list 'load-path (expand-file-name "../lisp" (file-name-directory load-file-name)))
(add-to-list 'load-path (expand-file-name "../lisp/core" (file-name-directory load-file-name)))
(add-to-list 'load-path (expand-file-name "../lisp/support" (file-name-directory load-file-name)))

;; Disable auto-init during testing
(setq efrit-auto-initialize nil)
(require 'efrit-spinner)

;;; Spinner Frame Type Tests

(ert-deftest test-spinner-frames-is-vector ()
  "Test that `efrit-spinner-frames' is a vector, not a list.
`efrit-spinner--get-frame' calls `aref' on this value, which signals
a type error if given a list."
  (should (vectorp efrit-spinner-frames)))

(ert-deftest test-spinner-frames-nonempty ()
  "Test that spinner frames contains at least one frame."
  (should (> (length efrit-spinner-frames) 0)))

(ert-deftest test-spinner-get-frame-returns-string ()
  "Test that `efrit-spinner--get-frame' returns a string.
This exercises the `aref' call that crashes when frames is a list."
  (let ((efrit-spinner--frame-index 0))
    (should (stringp (efrit-spinner--get-frame)))))

(ert-deftest test-spinner-get-frame-wraps-around ()
  "Test that frame index wraps correctly via modular arithmetic."
  (let* ((frame-count (length efrit-spinner-frames))
         (efrit-spinner--frame-index frame-count))
    (should (stringp (efrit-spinner--get-frame)))
    (should (equal (efrit-spinner--get-frame)
                   (let ((efrit-spinner--frame-index 0))
                     (efrit-spinner--get-frame))))))

(provide 'test-efrit-spinner)
;;; test-efrit-spinner.el ends here
