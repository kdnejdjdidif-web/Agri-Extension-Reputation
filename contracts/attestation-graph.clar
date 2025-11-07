;; Attestation Graph Contract
;; Manages reputation system for agricultural extension workers through upvotes, endorsements, and decay mechanics

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-INVALID-AMOUNT (err u101))
(define-constant ERR-USER-NOT-FOUND (err u102))
(define-constant ERR-ALREADY-VOTED (err u103))
(define-constant ERR-INVALID-CONTENT (err u104))
(define-constant ERR-SELF-ENDORSEMENT (err u105))
(define-constant ERR-ALREADY-ENDORSED (err u106))

;; Decay constants
(define-constant DECAY-RATE u5) ;; 5% decay per period
(define-constant DECAY-PERIOD u144) ;; ~1 day in blocks (144 blocks)
(define-constant UPVOTE-WEIGHT u10)
(define-constant ENDORSEMENT-WEIGHT u50)

;; Data Variables
(define-data-var total-users uint u0)
(define-data-var total-content uint u0)
(define-data-var last-decay-block uint u0)

;; Data Maps

;; Extension worker profiles
(define-map extension-workers
  principal
  {
    reputation-score: uint,
    total-upvotes: uint,
    total-endorsements: uint,
    content-count: uint,
    registered-at: uint,
    last-activity: uint,
    is-verified: bool
  }
)

;; Content metadata (advice, articles, posts)
(define-map content-items
  uint
  {
    creator: principal,
    upvotes: uint,
    created-at: uint,
    title: (string-ascii 100),
    category: (string-ascii 50),
    is-active: bool
  }
)

;; Track who voted on what content
(define-map content-votes
  { content-id: uint, voter: principal }
  { voted-at: uint, weight: uint }
)

;; Track endorsements between workers
(define-map endorsements
  { endorser: principal, endorsee: principal }
  { endorsed-at: uint, strength: uint }
)

;; Endorsement count tracking
(define-map endorsement-counts
  principal
  uint
)

;; Read-only functions

(define-read-only (get-worker-profile (worker principal))
  (ok (map-get? extension-workers worker))
)

(define-read-only (get-content-details (content-id uint))
  (ok (map-get? content-items content-id))
)

(define-read-only (get-reputation-score (worker principal))
  (ok (get reputation-score (default-to 
    { reputation-score: u0, total-upvotes: u0, total-endorsements: u0, 
      content-count: u0, registered-at: u0, last-activity: u0, is-verified: false }
    (map-get? extension-workers worker)
  )))
)

(define-read-only (has-voted (content-id uint) (voter principal))
  (ok (is-some (map-get? content-votes { content-id: content-id, voter: voter })))
)

(define-read-only (has-endorsed (endorser principal) (endorsee principal))
  (ok (is-some (map-get? endorsements { endorser: endorser, endorsee: endorsee })))
)

(define-read-only (get-total-users)
  (ok (var-get total-users))
)

(define-read-only (get-total-content)
  (ok (var-get total-content))
)

(define-read-only (calculate-decayed-reputation (worker principal))
  (let (
    (profile (unwrap! (map-get? extension-workers worker) (ok u0)))
    (current-block stacks-block-height)
    (last-activity (get last-activity profile))
    (blocks-passed (- current-block last-activity))
    (decay-periods (/ blocks-passed DECAY-PERIOD))
    (current-reputation (get reputation-score profile))
  )
    (if (> decay-periods u0)
      (ok (- current-reputation (* decay-periods (/ (* current-reputation DECAY-RATE) u100))))
      (ok current-reputation)
    )
  )
)

;; Public functions

;; Register as an extension worker
(define-public (register-worker)
  (let (
    (caller tx-sender)
  )
    (asserts! (is-none (map-get? extension-workers caller)) ERR-NOT-AUTHORIZED)
    (map-set extension-workers caller {
      reputation-score: u0,
      total-upvotes: u0,
      total-endorsements: u0,
      content-count: u0,
      registered-at: stacks-block-height,
      last-activity: stacks-block-height,
      is-verified: false
    })
    (var-set total-users (+ (var-get total-users) u1))
    (ok true)
  )
)

;; Create content (advice, article, post)
(define-public (create-content (title (string-ascii 100)) (category (string-ascii 50)))
  (let (
    (caller tx-sender)
    (content-id (+ (var-get total-content) u1))
    (profile (unwrap! (map-get? extension-workers caller) ERR-USER-NOT-FOUND))
  )
    (map-set content-items content-id {
      creator: caller,
      upvotes: u0,
      created-at: stacks-block-height,
      title: title,
      category: category,
      is-active: true
    })
    (map-set extension-workers caller 
      (merge profile { 
        content-count: (+ (get content-count profile) u1),
        last-activity: stacks-block-height 
      })
    )
    (var-set total-content content-id)
    (ok content-id)
  )
)

;; Upvote content
(define-public (upvote-content (content-id uint))
  (let (
    (voter tx-sender)
    (content (unwrap! (map-get? content-items content-id) ERR-INVALID-CONTENT))
    (creator (get creator content))
    (creator-profile (unwrap! (map-get? extension-workers creator) ERR-USER-NOT-FOUND))
  )
    (asserts! (is-none (map-get? content-votes { content-id: content-id, voter: voter })) ERR-ALREADY-VOTED)
    (asserts! (get is-active content) ERR-INVALID-CONTENT)
    
    ;; Record the vote
    (map-set content-votes { content-id: content-id, voter: voter } 
      { voted-at: stacks-block-height, weight: UPVOTE-WEIGHT }
    )
    
    ;; Update content upvotes
    (map-set content-items content-id 
      (merge content { upvotes: (+ (get upvotes content) u1) })
    )
    
    ;; Update creator reputation
    (map-set extension-workers creator
      (merge creator-profile {
        reputation-score: (+ (get reputation-score creator-profile) UPVOTE-WEIGHT),
        total-upvotes: (+ (get total-upvotes creator-profile) u1),
        last-activity: stacks-block-height
      })
    )
    (ok true)
  )
)

;; Endorse another extension worker
(define-public (endorse-worker (endorsee principal))
  (let (
    (endorser tx-sender)
    (endorser-profile (unwrap! (map-get? extension-workers endorser) ERR-USER-NOT-FOUND))
    (endorsee-profile (unwrap! (map-get? extension-workers endorsee) ERR-USER-NOT-FOUND))
  )
    (asserts! (not (is-eq endorser endorsee)) ERR-SELF-ENDORSEMENT)
    (asserts! (is-none (map-get? endorsements { endorser: endorser, endorsee: endorsee })) ERR-ALREADY-ENDORSED)
    
    ;; Record endorsement
    (map-set endorsements { endorser: endorser, endorsee: endorsee }
      { endorsed-at: stacks-block-height, strength: ENDORSEMENT-WEIGHT }
    )
    
    ;; Update endorsee reputation
    (map-set extension-workers endorsee
      (merge endorsee-profile {
        reputation-score: (+ (get reputation-score endorsee-profile) ENDORSEMENT-WEIGHT),
        total-endorsements: (+ (get total-endorsements endorsee-profile) u1),
        last-activity: stacks-block-height
      })
    )
    
    ;; Update endorsement count
    (map-set endorsement-counts endorsee 
      (+ (default-to u0 (map-get? endorsement-counts endorsee)) u1)
    )
    
    (ok true)
  )
)

;; Apply reputation decay (can be called by anyone)
(define-public (apply-decay (worker principal))
  (let (
    (profile (unwrap! (map-get? extension-workers worker) ERR-USER-NOT-FOUND))
    (decayed-rep (unwrap! (calculate-decayed-reputation worker) ERR-USER-NOT-FOUND))
  )
    (map-set extension-workers worker
      (merge profile {
        reputation-score: decayed-rep,
        last-activity: stacks-block-height
      })
    )
    (ok decayed-rep)
  )
)

;; Verify a worker (only contract owner)
(define-public (verify-worker (worker principal))
  (let (
    (profile (unwrap! (map-get? extension-workers worker) ERR-USER-NOT-FOUND))
  )
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (map-set extension-workers worker
      (merge profile { is-verified: true })
    )
    (ok true)
  )
)

;; Deactivate content (only creator or contract owner)
(define-public (deactivate-content (content-id uint))
  (let (
    (content (unwrap! (map-get? content-items content-id) ERR-INVALID-CONTENT))
    (creator (get creator content))
  )
    (asserts! (or (is-eq tx-sender creator) (is-eq tx-sender CONTRACT-OWNER)) ERR-NOT-AUTHORIZED)
    (map-set content-items content-id
      (merge content { is-active: false })
    )
    (ok true)
  )
)

;; title: attestation-graph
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

