;; title: unsubscribe-procrastination-index
;; version: 1.0.0
;; summary: Tracks email unsubscribe procrastination patterns
;; description: Measures scroll-and-delete speed versus actually clicking unsubscribe

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-invalid-action (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-not-found (err u103))
(define-constant err-invalid-value (err u104))
(define-constant err-unauthorized (err u105))

;; Action types
(define-constant action-deleted u1)
(define-constant action-unsubscribed u2)

;; Data Variables
(define-data-var total-deletes uint u0)
(define-data-var total-unsubscribes uint u0)
(define-data-var global-procrastination-score uint u0)
(define-data-var contract-active bool true)

;; Data Maps
;; User statistics tracking
(define-map user-stats
  principal
  {
    deletes-count: uint,
    unsubscribes-count: uint,
    total-delete-time: uint,
    total-unsubscribe-time: uint,
    procrastination-score: uint,
    last-action-block: uint,
    total-actions: uint
  }
)

;; Individual action records
(define-map action-records
  { user: principal, action-id: uint }
  {
    action-type: uint,
    time-spent: uint,
    block-height: uint,
    email-count: uint
  }
)

;; User action counter
(define-map user-action-counter
  principal
  uint
)

;; Leaderboard tracking (top procrastinators)
(define-map procrastination-leaderboard
  uint
  { user: principal, score: uint }
)

(define-data-var leaderboard-size uint u0)

;; Public Functions

;; Record a delete action (without unsubscribing)
(define-public (record-delete (time-spent uint) (email-count uint))
  (let
    (
      (user tx-sender)
      (current-stats (default-to 
        {
          deletes-count: u0,
          unsubscribes-count: u0,
          total-delete-time: u0,
          total-unsubscribe-time: u0,
          procrastination-score: u0,
          last-action-block: u0,
          total-actions: u0
        }
        (map-get? user-stats user)
      ))
      (action-id (get-next-action-id user))
    )
    (asserts! (var-get contract-active) err-unauthorized)
    (asserts! (> time-spent u0) err-invalid-value)
    (asserts! (> email-count u0) err-invalid-value)
    
    ;; Record the action
    (map-set action-records
      { user: user, action-id: action-id }
      {
        action-type: action-deleted,
        time-spent: time-spent,
        block-height: stacks-block-height,
        email-count: email-count
      }
    )
    
    ;; Update user stats
    (map-set user-stats user
      {
        deletes-count: (+ (get deletes-count current-stats) email-count),
        unsubscribes-count: (get unsubscribes-count current-stats),
        total-delete-time: (+ (get total-delete-time current-stats) time-spent),
        total-unsubscribe-time: (get total-unsubscribe-time current-stats),
        procrastination-score: (calculate-procrastination-score 
          (+ (get deletes-count current-stats) email-count)
          (get unsubscribes-count current-stats)
        ),
        last-action-block: stacks-block-height,
        total-actions: (+ (get total-actions current-stats) u1)
      }
    )
    
    ;; Update global counters
    (var-set total-deletes (+ (var-get total-deletes) email-count))
    
    (ok action-id)
  )
)

;; Record an unsubscribe action
(define-public (record-unsubscribe (time-spent uint) (email-count uint))
  (let
    (
      (user tx-sender)
      (current-stats (default-to 
        {
          deletes-count: u0,
          unsubscribes-count: u0,
          total-delete-time: u0,
          total-unsubscribe-time: u0,
          procrastination-score: u0,
          last-action-block: u0,
          total-actions: u0
        }
        (map-get? user-stats user)
      ))
      (action-id (get-next-action-id user))
    )
    (asserts! (var-get contract-active) err-unauthorized)
    (asserts! (> time-spent u0) err-invalid-value)
    (asserts! (> email-count u0) err-invalid-value)
    
    ;; Record the action
    (map-set action-records
      { user: user, action-id: action-id }
      {
        action-type: action-unsubscribed,
        time-spent: time-spent,
        block-height: stacks-block-height,
        email-count: email-count
      }
    )
    
    ;; Update user stats
    (map-set user-stats user
      {
        deletes-count: (get deletes-count current-stats),
        unsubscribes-count: (+ (get unsubscribes-count current-stats) email-count),
        total-delete-time: (get total-delete-time current-stats),
        total-unsubscribe-time: (+ (get total-unsubscribe-time current-stats) time-spent),
        procrastination-score: (calculate-procrastination-score 
          (get deletes-count current-stats)
          (+ (get unsubscribes-count current-stats) email-count)
        ),
        last-action-block: stacks-block-height,
        total-actions: (+ (get total-actions current-stats) u1)
      }
    )
    
    ;; Update global counters
    (var-set total-unsubscribes (+ (var-get total-unsubscribes) email-count))
    
    (ok action-id)
  )
)

;; Toggle contract active state (owner only)
(define-public (toggle-contract-state)
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (var-set contract-active (not (var-get contract-active)))
    (ok (var-get contract-active))
  )
)

;; Read-Only Functions

;; Get user statistics
(define-read-only (get-user-stats (user principal))
  (ok (map-get? user-stats user))
)

;; Get specific action record
(define-read-only (get-action-record (user principal) (action-id uint))
  (ok (map-get? action-records { user: user, action-id: action-id }))
)

;; Get global statistics
(define-read-only (get-global-stats)
  (ok {
    total-deletes: (var-get total-deletes),
    total-unsubscribes: (var-get total-unsubscribes),
    procrastination-score: (var-get global-procrastination-score),
    contract-active: (var-get contract-active)
  })
)

;; Calculate procrastination ratio for a user
(define-read-only (get-procrastination-ratio (user principal))
  (let
    (
      (stats (map-get? user-stats user))
    )
    (match stats
      user-data
        (let
          (
            (deletes (get deletes-count user-data))
            (unsubscribes (get unsubscribes-count user-data))
            (total (+ deletes unsubscribes))
          )
          (if (is-eq total u0)
            (ok u0)
            (ok (/ (* deletes u100) total))
          )
        )
      (ok u0)
    )
  )
)

;; Get average delete time for user
(define-read-only (get-average-delete-time (user principal))
  (let
    (
      (stats (map-get? user-stats user))
    )
    (match stats
      user-data
        (let
          (
            (total-time (get total-delete-time user-data))
            (count (get deletes-count user-data))
          )
          (if (is-eq count u0)
            (ok u0)
            (ok (/ total-time count))
          )
        )
      (ok u0)
    )
  )
)

;; Get average unsubscribe time for user
(define-read-only (get-average-unsubscribe-time (user principal))
  (let
    (
      (stats (map-get? user-stats user))
    )
    (match stats
      user-data
        (let
          (
            (total-time (get total-unsubscribe-time user-data))
            (count (get unsubscribes-count user-data))
          )
          (if (is-eq count u0)
            (ok u0)
            (ok (/ total-time count))
          )
        )
      (ok u0)
    )
  )
)

;; Check if contract is active
(define-read-only (is-contract-active)
  (ok (var-get contract-active))
)

;; Private Functions

;; Get next action ID for user
(define-private (get-next-action-id (user principal))
  (let
    (
      (current-id (default-to u0 (map-get? user-action-counter user)))
      (next-id (+ current-id u1))
    )
    (map-set user-action-counter user next-id)
    next-id
  )
)

;; Calculate procrastination score based on delete/unsubscribe ratio
(define-private (calculate-procrastination-score (deletes uint) (unsubscribes uint))
  (let
    (
      (total (+ deletes unsubscribes))
    )
    (if (is-eq total u0)
      u0
      ;; Score = (deletes / total) * 1000 for precision
      (/ (* deletes u1000) total)
    )
  )
)
