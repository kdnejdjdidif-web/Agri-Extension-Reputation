;; Grant Matching Contract
;; Implements quadratic funding for high-impact agricultural advice projects

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u200))
(define-constant ERR-INVALID-AMOUNT (err u201))
(define-constant ERR-PROJECT-NOT-FOUND (err u202))
(define-constant ERR-PROJECT-INACTIVE (err u203))
(define-constant ERR-ALREADY-CONTRIBUTED (err u204))
(define-constant ERR-ROUND-NOT-ACTIVE (err u205))
(define-constant ERR-INSUFFICIENT-POOL (err u206))
(define-constant ERR-ROUND-NOT-ENDED (err u207))

;; Minimum contribution amounts
(define-constant MIN-CONTRIBUTION u1000000) ;; 1 STX in microSTX
(define-constant MIN-PROJECT-GOAL u10000000) ;; 10 STX

;; Data Variables
(define-data-var total-projects uint u0)
(define-data-var current-round uint u1)
(define-data-var matching-pool uint u0)
(define-data-var round-active bool false)
(define-data-var round-start-block uint u0)
(define-data-var round-end-block uint u0)

;; Data Maps

;; Project registry
(define-map projects
  uint
  {
    creator: principal,
    title: (string-ascii 100),
    description: (string-ascii 500),
    goal: uint,
    total-raised: uint,
    total-contributors: uint,
    quadratic-score: uint,
    matching-amount: uint,
    created-at: uint,
    round-id: uint,
    is-active: bool,
    is-finalized: bool
  }
)

;; Track contributions per project per contributor
(define-map contributions
  { project-id: uint, contributor: principal }
  { amount: uint, contributed-at: uint, round-id: uint }
)

;; Track total contributions by contributor in a round
(define-map round-contributor-totals
  { round-id: uint, contributor: principal }
  uint
)

;; Track project IDs per round
(define-map round-projects
  { round-id: uint, project-index: uint }
  uint
)

;; Count of projects in each round
(define-map round-project-counts
  uint
  uint
)

;; Matching pool per round
(define-map round-pools
  uint
  uint
)

;; Read-only functions

(define-read-only (get-project-details (project-id uint))
  (ok (map-get? projects project-id))
)

(define-read-only (get-contribution (project-id uint) (contributor principal))
  (ok (map-get? contributions { project-id: project-id, contributor: contributor }))
)

(define-read-only (get-current-round)
  (ok (var-get current-round))
)

(define-read-only (get-round-status)
  (ok {
    round-id: (var-get current-round),
    is-active: (var-get round-active),
    start-block: (var-get round-start-block),
    end-block: (var-get round-end-block),
    matching-pool: (var-get matching-pool),
    current-block: stacks-block-height
  })
)

(define-read-only (get-matching-pool)
  (ok (var-get matching-pool))
)

(define-read-only (is-round-active)
  (ok (var-get round-active))
)

(define-read-only (get-total-projects)
  (ok (var-get total-projects))
)

;; Calculate quadratic funding score for a project
(define-read-only (calculate-qf-score (project-id uint))
  (let (
    (project (unwrap! (map-get? projects project-id) (ok u0)))
    (contributors (get total-contributors project))
  )
    ;; Simplified QF: square root of sum of square roots of contributions
    ;; For this implementation, we approximate with contributor count squared
    (ok (* contributors contributors))
  )
)

;; Public functions

;; Start a new funding round (only contract owner)
(define-public (start-round (duration uint))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (asserts! (not (var-get round-active)) ERR-ROUND-NOT-ACTIVE)
    (asserts! (> duration u0) ERR-INVALID-AMOUNT)
    
    (var-set round-active true)
    (var-set round-start-block stacks-block-height)
    (var-set round-end-block (+ stacks-block-height duration))
    (var-set current-round (+ (var-get current-round) u1))
    (map-set round-pools (var-get current-round) (var-get matching-pool))
    
    (ok (var-get current-round))
  )
)

;; End current funding round (only contract owner)
(define-public (end-round)
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (asserts! (var-get round-active) ERR-ROUND-NOT-ACTIVE)
    (asserts! (>= stacks-block-height (var-get round-end-block)) ERR-ROUND-NOT-ENDED)
    
    (var-set round-active false)
    (ok true)
  )
)

;; Add funds to matching pool (anyone can contribute)
(define-public (fund-matching-pool (amount uint))
  (begin
    (asserts! (>= amount MIN-CONTRIBUTION) ERR-INVALID-AMOUNT)
    (try! (stx-transfer? amount tx-sender (as-contract tx-sender)))
    (var-set matching-pool (+ (var-get matching-pool) amount))
    (ok (var-get matching-pool))
  )
)

;; Register a new project
(define-public (register-project 
  (title (string-ascii 100)) 
  (description (string-ascii 500)) 
  (goal uint))
  (let (
    (project-id (+ (var-get total-projects) u1))
    (current-round-id (var-get current-round))
  )
    (asserts! (var-get round-active) ERR-ROUND-NOT-ACTIVE)
    (asserts! (>= goal MIN-PROJECT-GOAL) ERR-INVALID-AMOUNT)
    
    (map-set projects project-id {
      creator: tx-sender,
      title: title,
      description: description,
      goal: goal,
      total-raised: u0,
      total-contributors: u0,
      quadratic-score: u0,
      matching-amount: u0,
      created-at: stacks-block-height,
      round-id: current-round-id,
      is-active: true,
      is-finalized: false
    })
    
    ;; Add project to round tracking
    (let (
      (round-project-count (default-to u0 (map-get? round-project-counts current-round-id)))
    )
      (map-set round-projects { round-id: current-round-id, project-index: round-project-count } project-id)
      (map-set round-project-counts current-round-id (+ round-project-count u1))
    )
    
    (var-set total-projects project-id)
    (ok project-id)
  )
)

;; Contribute to a project
(define-public (contribute-to-project (project-id uint) (amount uint))
  (let (
    (project (unwrap! (map-get? projects project-id) ERR-PROJECT-NOT-FOUND))
    (contributor tx-sender)
    (current-round-id (var-get current-round))
  )
    (asserts! (var-get round-active) ERR-ROUND-NOT-ACTIVE)
    (asserts! (get is-active project) ERR-PROJECT-INACTIVE)
    (asserts! (is-eq (get round-id project) current-round-id) ERR-ROUND-NOT-ACTIVE)
    (asserts! (>= amount MIN-CONTRIBUTION) ERR-INVALID-AMOUNT)
    (asserts! (is-none (map-get? contributions { project-id: project-id, contributor: contributor })) 
      ERR-ALREADY-CONTRIBUTED)
    
    ;; Transfer STX to contract
    (try! (stx-transfer? amount contributor (as-contract tx-sender)))
    
    ;; Record contribution
    (map-set contributions { project-id: project-id, contributor: contributor }
      { amount: amount, contributed-at: stacks-block-height, round-id: current-round-id }
    )
    
    ;; Update project stats
    (map-set projects project-id
      (merge project {
        total-raised: (+ (get total-raised project) amount),
        total-contributors: (+ (get total-contributors project) u1)
      })
    )
    
    ;; Update round contributor totals
    (map-set round-contributor-totals { round-id: current-round-id, contributor: contributor }
      (+ amount (default-to u0 (map-get? round-contributor-totals 
        { round-id: current-round-id, contributor: contributor })))
    )
    
    (ok true)
  )
)

;; Calculate and distribute matching funds for a project
(define-public (distribute-matching (project-id uint))
  (let (
    (project (unwrap! (map-get? projects project-id) ERR-PROJECT-NOT-FOUND))
    (qf-score (unwrap! (calculate-qf-score project-id) ERR-PROJECT-NOT-FOUND))
    (round-pool (unwrap! (map-get? round-pools (get round-id project)) ERR-INSUFFICIENT-POOL))
  )
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (asserts! (not (var-get round-active)) ERR-ROUND-NOT-ACTIVE)
    (asserts! (not (get is-finalized project)) ERR-PROJECT-INACTIVE)
    
    ;; Simplified matching calculation: proportional to QF score
    ;; In production, this would sum all QF scores and distribute proportionally
    (let (
      (matching-amount (/ (* round-pool qf-score) u100)) ;; Simplified formula
    )
      (asserts! (<= matching-amount round-pool) ERR-INSUFFICIENT-POOL)
      
      ;; Update project with matching amount
      (map-set projects project-id
        (merge project {
          quadratic-score: qf-score,
          matching-amount: matching-amount,
          is-finalized: true
        })
      )
      
      ;; Transfer matching funds to project creator
      (try! (as-contract (stx-transfer? matching-amount tx-sender (get creator project))))
      
      ;; Transfer raised funds to project creator
      (try! (as-contract (stx-transfer? (get total-raised project) tx-sender (get creator project))))
      
      ;; Update matching pool
      (map-set round-pools (get round-id project) (- round-pool matching-amount))
      
      (ok matching-amount)
    )
  )
)

;; Deactivate a project (only creator or contract owner)
(define-public (deactivate-project (project-id uint))
  (let (
    (project (unwrap! (map-get? projects project-id) ERR-PROJECT-NOT-FOUND))
  )
    (asserts! (or (is-eq tx-sender (get creator project)) (is-eq tx-sender CONTRACT-OWNER)) 
      ERR-NOT-AUTHORIZED)
    (map-set projects project-id
      (merge project { is-active: false })
    )
    (ok true)
  )
)

;; title: grant-matching
;; version:
;; summary:
;; description:

;; traits
;;

;; token definitions
;;

;; constants
;;

;; data vars
;;

;; data maps
;;

;; public functions
;;

;; read only functions
;;

;; private functions
;;

