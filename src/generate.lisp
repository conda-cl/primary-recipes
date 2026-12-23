(in-package :rattler-recipe-manager)

(defun git (dir &rest args)
  (string-trim '(#\Newline)
               (uiop:run-program `("git" "-C" ,(namestring dir) ,@args)
                                 :output :string)))

(defun repo-basename (url)
  "https://host/owner/Foo.git, git@host:owner/Foo.git/ -> \"foo\""
  (let* ((name (car (last (uiop:split-string (string-right-trim "/" url)
                                             :separator "/:"))))
         (end (if (uiop:string-suffix-p name ".git")
                  (- (length name) 4)
                  (length name))))
    (string-downcase (subseq name 0 end))))

(defun version-from-ref (src ref)
  "REF is a tag: drop a leading v. With no REF, use a date pseudo-version."
  (cond ((null ref)
         (format nil "0.0.0.~A"
                 (git src "log" "-1" "--format=%cd" "--date=format:%Y.%m.%d")))
        ((uiop:string-prefix-p "v" ref) (subseq ref 1))
        (t ref)))

(defun generate-recipe (name git-url &key ref)
  "Clone GIT-URL, write OUTPUT-ROOT/NAME/recipe.yaml, return its pathname."
  (when (string= ref "") (setf ref nil))
  (let+ ((tmp (uiop:ensure-directory-pathname
               (uiop:run-program '("mktemp" "-d") :output '(:string :stripped t))))
         (src (merge-pathnames "src/" tmp))
         (recipe-file (recipe-path name))
         ((&values dot-url url) (if (uiop:string-suffix-p git-url ".git")
                                    (values git-url
                                            (subseq git-url 0 (- (length git-url) 4)))
                                    (values (concatenate 'string git-url ".git")
                                            git-url)))
         (https-p (uiop:string-prefix-p "https" url)))

    (if https-p
        (uiop:run-program
         (if ref
             (list "git" "clone" "--depth" "1" "--branch" ref "--quiet" git-url (namestring src))
             (list "git" "clone" "--depth" "1" "--quiet" git-url (namestring src))))
        (uiop:run-program
         (if ref
             (list "git" "clone" "--branch" ref "--quiet" git-url (namestring src))
             (list "git" "clone" "--quiet" git-url (namestring src)))))
    (ensure-directories-exist recipe-file)
    (with-open-file (out recipe-file :direction :output :if-exists :supersede)
      (let+ ((rev (or ref (git src "rev-parse" "HEAD")))
             (version (or ref
                          (uiop:with-current-directory (src)
                            (uiop:run-program
                             '("git" "log" "-1"
                               "--date=format:0.0.0.%Y.%m.%d"
                               "--format=%cd")
                             :output '(:string :stripped t)))))
             (system (repo-basename dot-url))
             (asdf-system (let* ((*package* (find-package :asdf-user))
                                 (file (merge-pathnames (make-pathname
                                                         :name system :type "asd")
                                                        src)))
                            (if (and (not (uiop:file-exists-p file))
                                     (uiop:string-prefix-p "cl-" system))
                                (progn
                                  (load (merge-pathnames (make-pathname
                                                          :name (subseq system 3)
                                                          :type "asd")
                                                         src))
                                  (setf system (subseq system 3)))
                                (load file))
                            (asdf:find-system system)))
             (recipe (make-instance 'recipe
                                    :name name
                                    :git dot-url
                                    :version version
                                    :documentation url
                                    :rev rev
                                    :system system
                                    :requirements
                                    (append
                                     '("cl-asdf")
                                     (asdf:system-depends-on asdf-system)
                                     (asdf:system-defsystem-depends-on asdf-system))
                                    :test-requirements '("sbcl")
                                    :license (asdf:system-license asdf-system)
                                    :summary (asdf:system-description asdf-system))))
        (write-recipe recipe out)))

    ;; Delete only if successful
    (uiop:delete-directory-tree tmp :validate t :if-does-not-exist :ignore)

    recipe-file))
