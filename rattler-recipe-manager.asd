(asdf:defsystem "rattler-recipe-manager"
  :depends-on ("alexandria"
               "cl-ppcre"
               "let-plus")
  :pathname #p"src/"
  :serial t
  :components ((:file "package")
               (:file "update")))
