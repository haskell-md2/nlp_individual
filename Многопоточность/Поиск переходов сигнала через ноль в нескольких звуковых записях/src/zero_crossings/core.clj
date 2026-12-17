(ns zero-crossings.core
  (:require [clojure.string :as str]
            [clojure.edn :as edn]))

(defn parse-recording
  [line]
  (let [trimmed (str/trim line)]
    (when (and (not (str/blank? trimmed))
               (not (str/starts-with? trimmed "#")))
      (mapv #(edn/read-string %) (str/split trimmed #"\s+")))))

(defn read-recordings
  [path]
  (->> (slurp path :encoding "UTF-8")
       str/split-lines
       (keep parse-recording)
       vec))

(defn count-zero-crossings
  [samples]
  (->> (partition 2 1 samples)
       (filter (fn [[a b]] (< (* a b) 0)))
       count))

(defn process-recordings
  [recordings]
  (let [futures (mapv (fn [rec] (future (count-zero-crossings rec))) recordings)]
    (mapv deref futures)))

(defn -main
  [& args]
  (let [path (or (first args) "recordings.txt")
        recordings (read-recordings path)]
    (println (str "Файл: " path))
    (println "Входные записи:")
    (doseq [rec recordings]
      (println "  " rec))
    (println "\nКоличество переходов через ноль:")
    (println "  " (process-recordings recordings))))