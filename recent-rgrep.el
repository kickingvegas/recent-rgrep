;;; recent-rgrep.el --- Sort rgrep by modification time  -*- lexical-binding: t; -*-

;; Copyright (C) 2025-2026 Charles Choi

;; Author: Charles Choi <kickingvegas@gmail.com>
;; URL: https://github.com/kickingvegas/recent-rgrep
;; Keywords: tools
;; Package-Version: 0.3.1-rc.1
;; Package-Requires: ((emacs "29.1"))

;; This program is free software; you can redistribute it and/or modify
;; it under the terms of the GNU General Public License as published by
;; the Free Software Foundation, either version 3 of the License, or
;; (at your option) any later version.

;; This program is distributed in the hope that it will be useful,
;; but WITHOUT ANY WARRANTY; without even the implied warranty of
;; MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
;; GNU General Public License for more details.

;; You should have received a copy of the GNU General Public License
;; along with this program.  If not, see <https://www.gnu.org/licenses/>.

;;; Commentary:

;;

;;; Code:
(require 'grep)

(defun recent-rgrep (regexp &optional files)
  "Recursively search REGEXP in FILES and sort by recent modification time.

From the current directory, this command shall recursively search files
for lines that match the pattern query that is entered in the first
prompt. The results are sorted in recently modified file order with the
most recent files presented at the top of the buffer. By default,
matching query is case-insensitive.

A second prompt to filter the extent of files to search is
presented. By default, the extent of files searched will be all
non-binary files. Pressing enter with no value on the second
prompt will accomplish this. If filtering is desired, then the
user can specify a file name glob expression via completion.

The list of different file name glob expressions can be
controlled via the customizable variable
`recent-rgrep-glob-extensions'.

The format of the query and the glob expression must be GNU grep
compatible.

If this command is invoked with a command prefix then the search will be
case-sensitive.

* Implementation Details

This command invokes the Bash script recent-rgrep which in turn
invokes grep to do a recursive search of query.

This script is configured to only look at non-binary files. It
will also not look into SCM directories such as .git.

* References

- Info node `(grep) Top'
- Info node `(grep) File and Directory Selection'
- Info node `(emacs) Arguments'"
  (interactive
   (progn
     (grep-compute-defaults)
     (let* ((regexp (grep-read-regexp))
	    (files (grep-read-files regexp)))
       (list regexp files))))

  (let ((commands (list "recent-rgrep")))
    (if current-prefix-arg
          (push "-c" commands))
      (if (not (string= files ""))
          (push (format "-f '%s'" files) commands))

      (push (format "'%s'" regexp) commands)

      (compilation-start (string-join (reverse commands) " ") #'grep-mode)))

(provide 'recent-rgrep)
;;; recent-rgrep.el ends here
