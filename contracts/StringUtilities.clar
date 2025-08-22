;; String Utilities Contract
;; A smart contract for string manipulation and formatting functions

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-invalid-input (err u101))
(define-constant err-string-too-long (err u102))

;; String storage for processed strings
(define-map processed-strings principal (string-ascii 256))
(define-data-var total-processed uint u0)

;; Function 1: String Concatenation with Separator
;; Concatenates two strings with a custom separator and stores the result
(define-public (concat-strings (str1 (string-ascii 100)) (str2 (string-ascii 100)) (separator (string-ascii 10)))
  (begin
    ;; Validate inputs are not empty
    (asserts! (> (len str1) u0) err-invalid-input)
    (asserts! (> (len str2) u0) err-invalid-input)
    
    ;; Create concatenated string with separator
    (let ((result (concat (concat str1 separator) str2)))
      ;; Store the processed string for the caller
      (map-set processed-strings tx-sender result)
      ;; Increment counter
      (var-set total-processed (+ (var-get total-processed) u1))
      ;; Return the concatenated result
      (ok result))))

;; Function 2: String Length Calculator and Validator
;; Calculates string length and validates it against a maximum length
(define-read-only (validate-string-length (input-string (string-ascii 256)) (max-length uint))
  (let ((string-length (len input-string)))
    (begin
      ;; Check if string meets length requirements
      (if (<= string-length max-length)
          ;; Return success with length info
          (ok {
            length: string-length,
            is-valid: true,
            max-allowed: max-length,
            remaining: (- max-length string-length),
            excess: u0
          })
          ;; Return failure with length info
          (ok {
            length: string-length,
            is-valid: false,
            max-allowed: max-length,
            remaining: u0,
            excess: (- string-length max-length)
          })))))

;; Helper function to get processed string for caller
(define-read-only (get-my-processed-string)
  (ok (map-get? processed-strings tx-sender)))

;; Helper function to get total processed count
(define-read-only (get-total-processed)
  (ok (var-get total-processed)))