;; StacksPay - Decentralized Payment Invoice Protocol
;; A smart contract system for managing payment requests on Stacks

;; Constants
(define-constant deployer tx-sender)
(define-constant err-deployer-only (err u100))
(define-constant err-payment-not-found (err u101))
(define-constant err-not-authorized (err u102))
(define-constant err-payment-completed (err u103))
(define-constant err-invalid-parameters (err u104))
(define-constant err-payment-overdue (err u105))

;; Data Variables
(define-data-var payment-counter uint u0)

;; Payment Request Status
(define-constant state-open u0)
(define-constant state-completed u1)
(define-constant state-voided u2)

;; Data Maps
(define-map payment-requests
  { request-id: uint }
  {
    payee: principal,
    payer: (optional principal),
    total: uint,
    memo: (string-ascii 256),
    state: uint,
    issued-at: uint,
    deadline: uint,
    settled-at: (optional uint),
    settled-by: (optional principal)
  }
)

(define-map payee-requests
  { payee: principal, request-id: uint }
  { enabled: bool }
)

(define-map payer-requests
  { payer: principal, request-id: uint }
  { enabled: bool }
)

;; Read-only functions

(define-read-only (fetch-payment-request (request-id uint))
  (map-get? payment-requests { request-id: request-id })
)

(define-read-only (fetch-payment-counter)
  (var-get payment-counter)
)

(define-read-only (check-if-completed (request-id uint))
  (match (map-get? payment-requests { request-id: request-id })
    request (is-eq (get state request) state-completed)
    false
  )
)

(define-read-only (check-if-overdue (request-id uint))
  (match (map-get? payment-requests { request-id: request-id })
    request (> stacks-block-height (get deadline request))
    false
  )
)

;; Public functions

(define-public (issue-payment-request 
  (total uint)
  (memo (string-ascii 256))
  (deadline uint)
  (payer (optional principal))
)
  (let
    (
      (request-id (+ (var-get payment-counter) u1))
    )
    (asserts! (> total u0) err-invalid-parameters)
    (asserts! (> deadline stacks-block-height) err-invalid-parameters)
    
    (map-set payment-requests
      { request-id: request-id }
      {
        payee: tx-sender,
        payer: payer,
        total: total,
        memo: memo,
        state: state-open,
        issued-at: stacks-block-height,
        deadline: deadline,
        settled-at: none,
        settled-by: none
      }
    )
    
    (map-set payee-requests
      { payee: tx-sender, request-id: request-id }
      { enabled: true }
    )
    
    ;; If payer is specified, add to their request list
    (match payer
      designated-payer (map-set payer-requests
        { payer: designated-payer, request-id: request-id }
        { enabled: true }
      )
      true
    )
    
    (var-set payment-counter request-id)
    (ok request-id)
  )
)

(define-public (settle-payment-request (request-id uint))
  (let
    (
      (request (unwrap! (map-get? payment-requests { request-id: request-id }) err-payment-not-found))
      (total (get total request))
    )
    ;; Check request is not already completed
    (asserts! (is-eq (get state request) state-open) err-payment-completed)
    
    ;; Check request is not overdue
    (asserts! (<= stacks-block-height (get deadline request)) err-payment-overdue)
    
    ;; If payer is specified, ensure only they can settle
    (match (get payer request)
      designated-payer (asserts! (is-eq tx-sender designated-payer) err-not-authorized)
      true
    )
    
    ;; Transfer STX from sender to payee
    (try! (stx-transfer? total tx-sender (get payee request)))
    
    ;; Update request state
    (map-set payment-requests
      { request-id: request-id }
      (merge request {
        state: state-completed,
        settled-at: (some stacks-block-height),
        settled-by: (some tx-sender)
      })
    )
    
    ;; Add to payer's completed requests if not already tracked
    (map-set payer-requests
      { payer: tx-sender, request-id: request-id }
      { enabled: true }
    )
    
    (ok true)
  )
)

(define-public (void-payment-request (request-id uint))
  (let
    (
      (request (unwrap! (map-get? payment-requests { request-id: request-id }) err-payment-not-found))
    )
    ;; Only payee can void
    (asserts! (is-eq tx-sender (get payee request)) err-not-authorized)
    
    ;; Can only void open requests
    (asserts! (is-eq (get state request) state-open) err-payment-completed)
    
    ;; Update request state
    (map-set payment-requests
      { request-id: request-id }
      (merge request { state: state-voided })
    )
    
    (ok true)
  )
)

(define-public (extend-payment-deadline (request-id uint) (new-deadline uint))
  (let
    (
      (request (unwrap! (map-get? payment-requests { request-id: request-id }) err-payment-not-found))
    )
    ;; Only payee can extend
    (asserts! (is-eq tx-sender (get payee request)) err-not-authorized)
    
    ;; Can only extend open requests
    (asserts! (is-eq (get state request) state-open) err-payment-completed)
    
    ;; New deadline must be in the future
    (asserts! (> new-deadline stacks-block-height) err-invalid-parameters)
    
    ;; Update deadline
    (map-set payment-requests
      { request-id: request-id }
      (merge request { deadline: new-deadline })
    )
    
    (ok true)
  )
)