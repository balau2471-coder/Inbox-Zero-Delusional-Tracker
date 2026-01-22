;; title: search-instead-of-filing-frequency
;; version: 1.0.0
;; summary: Tracks email search vs folder organization behavior
;; description: Logs reliance on search bar to avoid folder organization

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u200))
(define-constant err-invalid-action (err u201))
(define-constant err-not-found (err u202))
(define-constant err-invalid-value (err u203))
(define-constant err-unauthorized (err u204))
(define-constant err-overflow (err u205))

;; Action types
(define-constant action-search u1)
(define-constant action-folder-access u2)
(define-constant action-file u3)

;; Data Variables
(define-data-var total-searches uint u0)
(define-data-var total-folder-accesses uint u0)
(define-data-var total-filings uint u0)
(define-data-var global-avoidance-score uint u0)
(define-data-var contract-active bool true)

;; Data Maps

;; User behavior statistics
(define-map user-behavior
  principal
  {
    search-count: uint,
    folder-access-count: uint,
    filing-count: uint,
    total-search-time: uint,
    total-folder-time: uint,
    avoidance-score: uint,
    last-activity-block: uint,
    total-activities: uint,
    folders-created: uint
  }
)

;; Individual activity records
(define-map activity-records
  { user: principal, activity-id: uint }
  {
    action-type: uint,
    time-spent: uint,
    block-height: uint,
    success: bool,
    items-found: uint
  }
)

;; User activity counter
(define-map user-activity-counter
  principal
  uint
)

;; Folder usage tracking per user
(define-map folder-stats
  { user: principal, folder-name: (string-ascii 50) }
  {
    access-count: uint,
    last-accessed: uint,
    items-count: uint
  }
)

;; Search query tracking (anonymized)
(define-map search-patterns
  { user: principal, search-id: uint }
  {
    query-length: uint,
    results-found: uint,
    time-to-find: uint,
    block-height: uint
  }
)

;; Public Functions

;; Record a search action
(define-public (record-search (time-spent uint) (items-found uint))
  (let
    (
      (user tx-sender)
      (current-behavior (get-or-create-behavior user))
      (activity-id (get-next-activity-id user))
    )
    (asserts! (var-get contract-active) err-unauthorized)
    (asserts! (> time-spent u0) err-invalid-value)
    
    ;; Record the activity
    (map-set activity-records
      { user: user, activity-id: activity-id }
      {
        action-type: action-search,
        time-spent: time-spent,
        block-height: stacks-block-height,
        success: (> items-found u0),
        items-found: items-found
      }
    )
    
    ;; Update user behavior
    (map-set user-behavior user
      {
        search-count: (+ (get search-count current-behavior) u1),
        folder-access-count: (get folder-access-count current-behavior),
        filing-count: (get filing-count current-behavior),
        total-search-time: (+ (get total-search-time current-behavior) time-spent),
        total-folder-time: (get total-folder-time current-behavior),
        avoidance-score: (calculate-avoidance-score
          (+ (get search-count current-behavior) u1)
          (get filing-count current-behavior)
        ),
        last-activity-block: stacks-block-height,
        total-activities: (+ (get total-activities current-behavior) u1),
        folders-created: (get folders-created current-behavior)
      }
    )
    
    ;; Update global counters
    (var-set total-searches (+ (var-get total-searches) u1))
    
    (ok activity-id)
  )
)

;; Record folder access
(define-public (record-folder-access (folder-name (string-ascii 50)) (time-spent uint) (items-accessed uint))
  (let
    (
      (user tx-sender)
      (current-behavior (get-or-create-behavior user))
      (activity-id (get-next-activity-id user))
      (current-folder-stats (default-to
        { access-count: u0, last-accessed: u0, items-count: u0 }
        (map-get? folder-stats { user: user, folder-name: folder-name })
      ))
    )
    (asserts! (var-get contract-active) err-unauthorized)
    (asserts! (> time-spent u0) err-invalid-value)
    (asserts! (> (len folder-name) u0) err-invalid-value)
    
    ;; Record the activity
    (map-set activity-records
      { user: user, activity-id: activity-id }
      {
        action-type: action-folder-access,
        time-spent: time-spent,
        block-height: stacks-block-height,
        success: true,
        items-found: items-accessed
      }
    )
    
    ;; Update folder stats
    (map-set folder-stats
      { user: user, folder-name: folder-name }
      {
        access-count: (+ (get access-count current-folder-stats) u1),
        last-accessed: stacks-block-height,
        items-count: items-accessed
      }
    )
    
    ;; Update user behavior
    (map-set user-behavior user
      {
        search-count: (get search-count current-behavior),
        folder-access-count: (+ (get folder-access-count current-behavior) u1),
        filing-count: (get filing-count current-behavior),
        total-search-time: (get total-search-time current-behavior),
        total-folder-time: (+ (get total-folder-time current-behavior) time-spent),
        avoidance-score: (get avoidance-score current-behavior),
        last-activity-block: stacks-block-height,
        total-activities: (+ (get total-activities current-behavior) u1),
        folders-created: (get folders-created current-behavior)
      }
    )
    
    ;; Update global counters
    (var-set total-folder-accesses (+ (var-get total-folder-accesses) u1))
    
    (ok activity-id)
  )
)

;; Record filing an email into a folder
(define-public (record-filing (folder-name (string-ascii 50)) (items-filed uint))
  (let
    (
      (user tx-sender)
      (current-behavior (get-or-create-behavior user))
      (activity-id (get-next-activity-id user))
    )
    (asserts! (var-get contract-active) err-unauthorized)
    (asserts! (> items-filed u0) err-invalid-value)
    (asserts! (> (len folder-name) u0) err-invalid-value)
    
    ;; Record the activity
    (map-set activity-records
      { user: user, activity-id: activity-id }
      {
        action-type: action-file,
        time-spent: u0,
        block-height: stacks-block-height,
        success: true,
        items-found: items-filed
      }
    )
    
    ;; Update user behavior
    (map-set user-behavior user
      {
        search-count: (get search-count current-behavior),
        folder-access-count: (get folder-access-count current-behavior),
        filing-count: (+ (get filing-count current-behavior) items-filed),
        total-search-time: (get total-search-time current-behavior),
        total-folder-time: (get total-folder-time current-behavior),
        avoidance-score: (calculate-avoidance-score
          (get search-count current-behavior)
          (+ (get filing-count current-behavior) items-filed)
        ),
        last-activity-block: stacks-block-height,
        total-activities: (+ (get total-activities current-behavior) u1),
        folders-created: (get folders-created current-behavior)
      }
    )
    
    ;; Update global counters
    (var-set total-filings (+ (var-get total-filings) items-filed))
    
    (ok activity-id)
  )
)

;; Create a new folder (organizational effort)
(define-public (create-folder (folder-name (string-ascii 50)))
  (let
    (
      (user tx-sender)
      (current-behavior (get-or-create-behavior user))
    )
    (asserts! (var-get contract-active) err-unauthorized)
    (asserts! (> (len folder-name) u0) err-invalid-value)
    
    ;; Initialize folder stats
    (map-set folder-stats
      { user: user, folder-name: folder-name }
      {
        access-count: u0,
        last-accessed: stacks-block-height,
        items-count: u0
      }
    )
    
    ;; Update user behavior
    (map-set user-behavior user
      (merge current-behavior
        { folders-created: (+ (get folders-created current-behavior) u1) }
      )
    )
    
    (ok true)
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

;; Get user behavior statistics
(define-read-only (get-user-behavior (user principal))
  (ok (map-get? user-behavior user))
)

;; Get specific activity record
(define-read-only (get-activity-record (user principal) (activity-id uint))
  (ok (map-get? activity-records { user: user, activity-id: activity-id }))
)

;; Get folder statistics
(define-read-only (get-folder-stats (user principal) (folder-name (string-ascii 50)))
  (ok (map-get? folder-stats { user: user, folder-name: folder-name }))
)

;; Get global statistics
(define-read-only (get-global-stats)
  (ok {
    total-searches: (var-get total-searches),
    total-folder-accesses: (var-get total-folder-accesses),
    total-filings: (var-get total-filings),
    avoidance-score: (var-get global-avoidance-score),
    contract-active: (var-get contract-active)
  })
)

;; Calculate search-to-filing ratio
(define-read-only (get-search-filing-ratio (user principal))
  (let
    (
      (behavior (map-get? user-behavior user))
    )
    (match behavior
      user-data
        (let
          (
            (searches (get search-count user-data))
            (filings (get filing-count user-data))
            (total (+ searches filings))
          )
          (if (is-eq total u0)
            (ok u0)
            (ok (/ (* searches u100) total))
          )
        )
      (ok u0)
    )
  )
)

;; Get average search time
(define-read-only (get-average-search-time (user principal))
  (let
    (
      (behavior (map-get? user-behavior user))
    )
    (match behavior
      user-data
        (let
          (
            (total-time (get total-search-time user-data))
            (count (get search-count user-data))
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

;; Get organizational efficiency score
(define-read-only (get-efficiency-score (user principal))
  (let
    (
      (behavior (map-get? user-behavior user))
    )
    (match behavior
      user-data
        (let
          (
            (filings (get filing-count user-data))
            (folders (get folders-created user-data))
            (searches (get search-count user-data))
          )
          ;; Higher score = better organization
          ;; Score = (filings + folders * 10) / (searches + 1) * 100
          (ok (/ (* (+ filings (* folders u10)) u100) (+ searches u1)))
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

;; Get or create user behavior record
(define-private (get-or-create-behavior (user principal))
  (default-to
    {
      search-count: u0,
      folder-access-count: u0,
      filing-count: u0,
      total-search-time: u0,
      total-folder-time: u0,
      avoidance-score: u0,
      last-activity-block: u0,
      total-activities: u0,
      folders-created: u0
    }
    (map-get? user-behavior user)
  )
)

;; Get next activity ID for user
(define-private (get-next-activity-id (user principal))
  (let
    (
      (current-id (default-to u0 (map-get? user-activity-counter user)))
      (next-id (+ current-id u1))
    )
    (map-set user-activity-counter user next-id)
    next-id
  )
)

;; Calculate filing avoidance score
(define-private (calculate-avoidance-score (searches uint) (filings uint))
  (let
    (
      (total (+ searches filings))
    )
    (if (is-eq total u0)
      u0
      ;; Score = (searches / total) * 1000 for precision
      (/ (* searches u1000) total)
    )
  )
)
