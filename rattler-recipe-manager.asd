(asdf:defsystem "rattler-recipe-manager"
  :depends-on ("alexandria"
               "cl-ppcre"
               "let-plus"
               "nonreader-interpol")
  :pathname #p"src/"
  :serial t
  :components ((:file "package")
               (:file "utils")
               (:static-file "recipe-template.txt")
               (:file "recipe")
               (:file "generate")
               ;; (:file "update")
               ))
