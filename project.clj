(defproject gavmor/depthcrawl-manager "0.1.0-SNAPSHOT"
  ;; Declarative metadata only (kit 0.6: no Java/Leiningen anywhere).
  ;; The build manifest is app.edn; CI calls the kit reusable workflow,
  ;; locally `kit/bin/cosmo build <this-dir>` from a cljn-cosmo checkout.
  ;; Kept so editors/tooling that read project.clj still find the paths.
  :description "Setting-agnostic TTRPG depthcrawl & GM workbench (ClojureNative / cljn-cosmo)"
  :url "https://github.com/gavmor/depthcrawl-manager"
  :source-paths ["src" ".kit/src"]
  :test-paths ["test"]
  :resource-paths ["resources"]
  :main cli.core
  :cosmo {:app/name "depthcrawl-manager"
          :kit/version "0.6.0"
          :binaries [{:name "depthcrawl-gm"
                      :kind :gui
                      :entry studio.core
                      :capabilities #{:ui/core :diag/palanteer}}
                     {:name "depthcrawl-cli"
                      :kind :console
                      :entry cli.core
                      :capabilities #{:diag/palanteer}}]
          :source-paths ["src"]
          :resource-paths ["resources"]})
