;;; company-auctex-test.el --- Prefix tests  -*- lexical-binding: t; -*-

(require 'ert)
(require 'cl-lib)
(require 'company-auctex)

(ert-deftest company-auctex-command-prefix-equivalence ()
  "Preserve the original matches, including empty and long control words."
  (with-temp-buffer
    (setq major-mode 'latex-mode)
    (dolist (suffix (list "plain words" "\\a" "\\aLP" "" "\\" "\\a2"
                          "mix \\alp" "\\aa\naa" "\\\\double" "\\é" "\\ſ"
                          "Unicode β \\Gamma" "\\\" not a command"
                          (concat "\\" (make-string 1200 ?a))))
      (erase-buffer)
      (insert "A \\command followed by prose.\n" suffix)
      (dolist (fold '(t nil))
        (let* ((case-fold-search fold)
               (expected (company-auctex-prefix "\\\\\\([a-zA-Z]*\\)\\=")))
          (dolist (backend '(company-auctex-macros company-auctex-symbols
                             company-auctex-environments))
            (should (equal (funcall backend 'prefix) expected))))))))

(ert-deftest company-auctex-command-prefix-bounds-prose-search ()
  "Even on one long line, stop at the start of the current token."
  (with-temp-buffer
    (setq major-mode 'latex-mode)
    (insert (make-string 100000 ?a) " ")
    (let ((start (point))
          (original (symbol-function 'looking-back))
          (calls 0))
      (insert "prose")
      (cl-letf (((symbol-function 'looking-back)
                 (lambda (regexp &optional limit greedy)
                   (cl-incf calls)
                   (should (and limit (>= limit start)))
                   (funcall original regexp limit greedy))))
        (should-not (company-auctex-macros 'prefix))
        (should-not (company-auctex-symbols 'prefix))
        (should-not (company-auctex-environments 'prefix))
        (should (= calls 3))))))

(ert-deftest company-auctex-multiline-arguments ()
  (with-temp-buffer
    (setq major-mode 'latex-mode)
    (insert "\\ref{sec:\nchap")
    (should (equal (company-auctex-labels 'prefix) "sec:\nchap"))
    (erase-buffer)
    (insert "\\cite{author\nkey")
    (should (equal (company-auctex-bibs 'prefix) "author\nkey"))))

;;; company-auctex-test.el ends here
