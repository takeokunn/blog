(require 'ox-hugo)
(require 'org-roam)

(setq org-roam-db-location "./org-roam.db")
(setq org-id-locations-file "./.org-id-locations")
(setq org-roam-directory default-directory)

(org-roam-db-sync)

(defun collect-backlinks-string (backend)
  (when (org-roam-node-at-point)
    (goto-char (point-max))
    ;; Add a new header for the references
    (let* ((backlinks (org-roam-backlinks-get (org-roam-node-at-point) :unique t)))
      (when (> (length backlinks) 0)
        (insert "\n\n* Backlinks\n")
        (dolist (backlink backlinks)
          (message (concat "backlink: " (org-roam-node-title (org-roam-backlink-source-node backlink))))
          (let* ((source-node (org-roam-backlink-source-node backlink))
                 (node-id (org-roam-node-id source-node))
                 (title (org-roam-node-title source-node)))
            (insert
             (format "- [[id:%s][%s]]\n" node-id title))))))))

(add-hook 'org-export-before-processing-functions #'collect-backlinks-string)

(defun normalize-date-offset (_backend)
  "Rewrite a #+DATE offset written as +0900 to +09:00 in the export copy.
ox-hugo does not parse the offset without a colon and exports the date at
midnight, dropping the time."
  (save-excursion
    (goto-char (point-min))
    (let ((case-fold-search t))
      (while (re-search-forward "^\\(#\\+date:[ \t]+[0-9-]+T[0-9:]+[+-][0-9][0-9]\\)\\([0-9][0-9]\\)[ \t]*$" nil t)
        (replace-match "\\1:\\2" t)))))

(add-hook 'org-export-before-processing-functions #'normalize-date-offset)

(defun export-org-roam-files ()
  "Exports Org-Roam files to Hugo markdown."
  (interactive)
  (let ((org-id-extra-files (directory-files-recursively default-directory "org")))
    (dolist (f (append (file-expand-wildcards "org/about.org")
                       (file-expand-wildcards "org/diary/*.org")
                       (file-expand-wildcards "org/fleeting/*.org")
                       (file-expand-wildcards "org/index/*.org")
                       (file-expand-wildcards "org/literature/*.org")
                       (file-expand-wildcards "org/permanent/*.org")
                       (file-expand-wildcards "org/structure/*.org")
                       (file-expand-wildcards "org/poem/*.org")))
      (with-current-buffer (find-file f)
        (org-hugo-export-wim-to-md)))))
