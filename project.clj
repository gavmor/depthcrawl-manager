(defproject gavmor/depthcrawl-manager "0.1.0-SNAPSHOT"
  :description "Setting-agnostic TTRPG depthcrawl & GM workbench (ClojureNative / cljn-cosmo)"
  :url "https://github.com/gavmor/depthcrawl-manager"
  :source-paths ["src" ".kit/src"]
  :test-paths ["test"]
  :resource-paths ["resources"]
  :plugins [[org.jank-lang/lein-jank "2026.11-1"]]
  :middleware [leiningen.jank/middleware]
  :main cli.core
  :jank {:debug? false
         :optimization-level 0}
  :cosmo {:app/name "depthcrawl-manager"
          :kit/version "0.4.12"
          :binaries [{:name "depthcrawl-gm"
                      :kind :gui
                      :entry studio.core
                      :capabilities #{:ui/core :ui/test-driver}}
                     {:name "depthcrawl-cli"
                      :kind :console
                      :entry cli.core}]
          :source-paths ["src"]
          :resource-paths ["resources"]}
  :profiles {:debug {:target-dir "target/debug"
                     :jank {:debug? true
                            :optimization-level 0}}
             :release {:target-dir "target/release"
                       :jank {:debug? false
                              :optimization-level 3}}})
