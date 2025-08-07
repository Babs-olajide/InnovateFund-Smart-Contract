;; InnovateFund: Academic Grant Management Smart Contract

;; Constants
(define-constant ADMIN-PRINCIPAL tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-INADEQUATE-BALANCE (err u101))
(define-constant ERR-GRANT-NOT-EXISTS (err u103))
(define-constant ERR-INVALID-PARAMETER (err u104))

;; Grant status enum
(define-constant GRANT-STATE-PENDING u0)
(define-constant GRANT-STATE-ACTIVE u1)
(define-constant GRANT-STATE-FINISHED u2)

;; Data structures
(define-map academic-grants
    { grant-id: uint }
    {
        principal-investigator: principal,
        grant-name: (string-utf8 100),
        summary: (string-utf8 500),
        requested-amount: uint,
        raised-amount: uint,
        grant-state: uint
    }
)

;; Track grant IDs
(define-data-var next-grant-id uint u1)

;; Function to submit a new academic grant proposal
(define-public (submit-grant-proposal 
    (grant-name (string-utf8 100))
    (summary (string-utf8 500))
    (requested-amount uint))
    (begin
        ;; Validate inputs
        (asserts! (>= (len grant-name) u1) ERR-INVALID-PARAMETER)
        (asserts! (>= (len summary) u1) ERR-INVALID-PARAMETER)
        (asserts! (> requested-amount u0) ERR-INVALID-PARAMETER)

        ;; Generate grant ID
        (let ((grant-id (var-get next-grant-id)))
            ;; Create grant mapping
            (map-set academic-grants 
                { grant-id: grant-id }
                {
                    principal-investigator: tx-sender,
                    grant-name: grant-name,
                    summary: summary,
                    requested-amount: requested-amount,
                    raised-amount: u0,
                    grant-state: GRANT-STATE-PENDING
                }
            )

            ;; Increment grant ID
            (var-set next-grant-id (+ grant-id u1))

            ;; Return grant ID
            (ok grant-id)
        )
    )
)

;; Function to contribute to a grant
(define-public (contribute-to-grant (grant-id uint) (contribution-amount uint))
    (begin
        ;; Validate inputs
        (asserts! (> contribution-amount u0) ERR-INVALID-PARAMETER)
        (asserts! (> grant-id u0) ERR-INVALID-PARAMETER)

        ;; Retrieve grant
        (let ((grant-info (unwrap! (map-get? academic-grants { grant-id: grant-id }) ERR-GRANT-NOT-EXISTS)))
            ;; Ensure grant is in pending status
            (asserts! (is-eq (get grant-state grant-info) GRANT-STATE-PENDING) ERR-NOT-AUTHORIZED)

            ;; Check if contribution would exceed total required
            (asserts! 
                (<= (+ (get raised-amount grant-info) contribution-amount) (get requested-amount grant-info)) 
                ERR-INADEQUATE-BALANCE
            )

            ;; Transfer funds
            (try! (stx-transfer? contribution-amount tx-sender (as-contract tx-sender)))

            ;; Update grant funding
            (map-set academic-grants 
                { grant-id: grant-id }
                (merge grant-info {
                    raised-amount: (+ (get raised-amount grant-info) contribution-amount),
                    grant-state: (if (is-eq (+ (get raised-amount grant-info) contribution-amount) (get requested-amount grant-info)) 
                                GRANT-STATE-ACTIVE 
                                (get grant-state grant-info))
                })
            )

            (ok true)
        )
    )
)

;; Function to finalize a grant
(define-public (finalize-grant (grant-id uint))
    (begin
        ;; Validate inputs
        (asserts! (> grant-id u0) ERR-INVALID-PARAMETER)

        ;; Retrieve grant
        (let ((grant-info (unwrap! (map-get? academic-grants { grant-id: grant-id }) ERR-GRANT-NOT-EXISTS)))
            ;; Ensure sender is the principal investigator
            (asserts! (is-eq tx-sender (get principal-investigator grant-info)) ERR-NOT-AUTHORIZED)

            ;; Ensure grant is active
            (asserts! (is-eq (get grant-state grant-info) GRANT-STATE-ACTIVE) ERR-NOT-AUTHORIZED)

            ;; Update grant status to finished
            (map-set academic-grants 
                { grant-id: grant-id }
                (merge grant-info { grant-state: GRANT-STATE-FINISHED })
            )

            (ok true)
        )
    )
)