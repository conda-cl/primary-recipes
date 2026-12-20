(in-package :rattler-recipe-manager)

(defvar *quiet* nil)

(defun qformat (destination control-string &rest format-arguments)
  (unless *quiet*
    (apply #'format destination control-string format-arguments)))

(defun recipe-path (recipe-designator)
  (merge-pathnames (pathname
                    (format nil "recipes/~A/recipe.yaml"
                            (string-downcase recipe-designator)))
                   (asdf:system-source-directory "rattler-recipe-manager")))

(defun version-kind (version)
  (case (count #\. version)
    (5
     (if (uiop:string-prefix-p "0.0.0" version)
         :latest-commit
         :latest-tag-commit))
    (t
     :latest-tag)))
