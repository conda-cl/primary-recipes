(in-package :rattler-recipe-manager)

(defclass recipe ()
  ((name :initarg :name :accessor recipe-name)
   (system :initarg :system :accessor recipe-system)
   (version :initarg :version :accessor recipe-version)
   (git :initarg :git :accessor recipe-git)
   (documentation :initarg :documentation :accessor reader-documentation)
   (rev :initarg :rev :accessor recipe-rev)
   (requirements :initarg :requirements :accessor recipe-requirements)
   (test-requirements :initarg :test-requirements :accessor
                      recipe-test-requirements)
   (license :initarg :license :accessor recipe-license)
   (summary :initarg :summary :accessor recipe-summary)))

(defun write-recipe (recipe &optional (stream *standard-output*))
  (with-slots (name system version git documentation rev
               requirements test-requirements license summary)
      recipe
    (write-string
     (nonreader-interpol:interpolate-from-file
      #.(asdf:component-pathname
         (asdf:find-component "rattler-recipe-manager" "recipe-template.txt")))
     stream)))

