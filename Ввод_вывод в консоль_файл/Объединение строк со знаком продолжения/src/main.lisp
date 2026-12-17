(defun merge-continuation-lines ()
  (let ((buffer ""))
    (loop
      (let ((line (read-line *standard-input* nil nil)))

        (if (null line)
            (progn
              (when (plusp (length buffer))
                (write-line buffer))
              (return))
            (progn

              (when (and (> (length line) 0)
                         (char= (char line (1- (length line))) #\Return))
                (setf line (subseq line 0 (1- (length line)))))

              (if (and (> (length line) 0)
                       (char= (char line (1- (length line))) #\\))
                  (setf buffer
                        (concatenate 'string buffer
                                     (subseq line 0 (1- (length line)))))
                  (progn
                    (write-line (concatenate 'string buffer line))
                    (setf buffer "")))))))))

(merge-continuation-lines)