;; title: CraftDAO - Blockchain Verified Artisan Network
;; version: 1.0.0
;; summary: A decentralized platform for verifying authentic craftsmanship and supporting artisans
;; description: CraftDAO enables artisans to register, verify their work, and build reputation through blockchain verification

;; ===================================
;; CONSTANTS AND ERROR CODES
;; ===================================

;; Contract deployer
(define-constant CONTRACT-OWNER tx-sender)

;; Error codes
(define-constant ERR-UNAUTHORIZED (err u401))
(define-constant ERR-NOT-FOUND (err u404))
(define-constant ERR-ALREADY-EXISTS (err u409))
(define-constant ERR-INVALID-PARAMETERS (err u400))
(define-constant ERR-INSUFFICIENT-FUNDS (err u402))
(define-constant ERR-INVALID-STATUS (err u403))
(define-constant ERR-ALREADY-VERIFIED (err u405))
(define-constant ERR-NOT-VERIFIED (err u406))

;; Status constants
(define-constant STATUS-PENDING u0)
(define-constant STATUS-VERIFIED u1)
(define-constant STATUS-REJECTED u2)
(define-constant STATUS-SUSPENDED u3)

;; Craft categories
(define-constant CATEGORY-POTTERY u1)
(define-constant CATEGORY-WOODWORK u2)
(define-constant CATEGORY-TEXTILE u3)
(define-constant CATEGORY-METALWORK u4)
(define-constant CATEGORY-JEWELRY u5)
(define-constant CATEGORY-LEATHERWORK u6)
(define-constant CATEGORY-GLASSWORK u7)
(define-constant CATEGORY-OTHER u8)

;; Fee constants (in microSTX)
(define-constant REGISTRATION-FEE u1000000) ;; 1 STX
(define-constant VERIFICATION-FEE u500000)  ;; 0.5 STX
(define-constant LISTING-FEE u100000)      ;; 0.1 STX

;; ===================================
;; DATA VARIABLES
;; ===================================

;; Counter for unique IDs
(define-data-var next-artisan-id uint u1)
(define-data-var next-craft-id uint u1)
(define-data-var next-verification-id uint u1)

;; Platform statistics
(define-data-var total-artisans uint u0)
(define-data-var total-crafts uint u0)
(define-data-var total-verified-crafts uint u0)
(define-data-var platform-treasury uint u0)

;; ===================================
;; DATA MAPS
;; ===================================

;; Artisan registry
(define-map artisans
  { artisan-id: uint }
  {
    owner: principal,
    name: (string-utf8 100),
    bio: (string-utf8 500),
    location: (string-utf8 100),
    specialties: (list 5 uint),
    reputation-score: uint,
    total-crafts: uint,
    verified-crafts: uint,
    registration-block: uint,
    status: uint
  }
)

;; Principal to artisan ID mapping
(define-map principal-to-artisan
  { owner: principal }
  { artisan-id: uint }
)

;; Craft items registry
(define-map crafts
  { craft-id: uint }
  {
    artisan-id: uint,
    name: (string-utf8 100),
    description: (string-utf8 500),
    category: uint,
    materials: (string-utf8 200),
    techniques: (string-utf8 200),
    creation-time: uint,
    price: uint,
    verification-status: uint,
    verification-count: uint,
    creation-block: uint
  }
)

;; Verification records
(define-map verifications
  { verification-id: uint }
  {
    craft-id: uint,
    verifier: principal,
    authenticity-score: uint,
    comments: (string-utf8 300),
    verification-block: uint,
    status: uint
  }
)

;; Craft verification mapping (craft-id -> list of verification-ids)
(define-map craft-verifications
  { craft-id: uint }
  { verification-ids: (list 50 uint) }
)

;; Verifier qualifications
(define-map verified-verifiers
  { verifier: principal }
  {
    expertise-categories: (list 8 uint),
    verification-count: uint,
    reputation: uint,
    approved-by: principal,
    approval-block: uint
  }
)

;; ===================================
;; PUBLIC FUNCTIONS
;; ===================================

;; Register as an artisan
(define-public (register-artisan (name (string-utf8 100)) (bio (string-utf8 500)) 
                                (location (string-utf8 100)) (specialties (list 5 uint)))
  (let (
    (artisan-id (var-get next-artisan-id))
    (caller tx-sender)
  )
    ;; Check if artisan already registered
    (asserts! (is-none (map-get? principal-to-artisan { owner: caller })) ERR-ALREADY-EXISTS)
    ;; Validate parameters
    (asserts! (and (> (len name) u0) (<= (len name) u100)) ERR-INVALID-PARAMETERS)
    (asserts! (<= (len bio) u500) ERR-INVALID-PARAMETERS)
    (asserts! (<= (len location) u100) ERR-INVALID-PARAMETERS)
    ;; Check payment
    (try! (stx-transfer? REGISTRATION-FEE caller (as-contract tx-sender)))
    ;; Create artisan record
    (map-set artisans
      { artisan-id: artisan-id }
      {
        owner: caller,
        name: name,
        bio: bio,
        location: location,
        specialties: specialties,
        reputation-score: u100,
        total-crafts: u0,
        verified-crafts: u0,
        registration-block: stacks-block-height,
        status: STATUS-PENDING
      }
    )
    ;; Create principal mapping
    (map-set principal-to-artisan { owner: caller } { artisan-id: artisan-id })
    ;; Update counters
    (var-set next-artisan-id (+ artisan-id u1))
    (var-set total-artisans (+ (var-get total-artisans) u1))
    (var-set platform-treasury (+ (var-get platform-treasury) REGISTRATION-FEE))
    (print { event: "artisan-registered", artisan-id: artisan-id, owner: caller })
    (ok artisan-id)
  )
)

;; Add a craft item
(define-public (add-craft (name (string-utf8 100)) (description (string-utf8 500))
                         (category uint) (materials (string-utf8 200)) 
                         (techniques (string-utf8 200)) (creation-time uint) (price uint))
  (let (
    (craft-id (var-get next-craft-id))
    (caller tx-sender)
    (artisan-mapping (unwrap! (map-get? principal-to-artisan { owner: caller }) ERR-NOT-FOUND))
    (artisan-id (get artisan-id artisan-mapping))
  )
    ;; Validate parameters
    (asserts! (and (> (len name) u0) (<= (len name) u100)) ERR-INVALID-PARAMETERS)
    (asserts! (<= (len description) u500) ERR-INVALID-PARAMETERS)
    (asserts! (and (>= category u1) (<= category u8)) ERR-INVALID-PARAMETERS)
    (asserts! (<= (len materials) u200) ERR-INVALID-PARAMETERS)
    (asserts! (<= (len techniques) u200) ERR-INVALID-PARAMETERS)
    (asserts! (> creation-time u0) ERR-INVALID-PARAMETERS)
    ;; Check payment
    (try! (stx-transfer? LISTING-FEE caller (as-contract tx-sender)))
    ;; Create craft record
    (map-set crafts
      { craft-id: craft-id }
      {
        artisan-id: artisan-id,
        name: name,
        description: description,
        category: category,
        materials: materials,
        techniques: techniques,
        creation-time: creation-time,
        price: price,
        verification-status: STATUS-PENDING,
        verification-count: u0,
        creation-block: stacks-block-height
      }
    )
    ;; Initialize verification list
    (map-set craft-verifications { craft-id: craft-id } { verification-ids: (list) })
    ;; Update artisan craft count
    (update-artisan-craft-count artisan-id)
    ;; Update counters
    (var-set next-craft-id (+ craft-id u1))
    (var-set total-crafts (+ (var-get total-crafts) u1))
    (var-set platform-treasury (+ (var-get platform-treasury) LISTING-FEE))
    (print { event: "craft-added", craft-id: craft-id, artisan-id: artisan-id })
    (ok craft-id)
  )
)

;; Verify a craft item
(define-public (verify-craft (craft-id uint) (authenticity-score uint) (comments (string-utf8 300)))
  (let (
    (verification-id (var-get next-verification-id))
    (caller tx-sender)
    (craft-data (unwrap! (map-get? crafts { craft-id: craft-id }) ERR-NOT-FOUND))
    (verifier-data (map-get? verified-verifiers { verifier: caller }))
  )
    ;; Check if verifier is qualified (for now, allow anyone to verify)
    (asserts! (and (>= authenticity-score u1) (<= authenticity-score u100)) ERR-INVALID-PARAMETERS)
    (asserts! (<= (len comments) u300) ERR-INVALID-PARAMETERS)
    ;; Check payment
    (try! (stx-transfer? VERIFICATION-FEE caller (as-contract tx-sender)))
    ;; Create verification record
    (map-set verifications
      { verification-id: verification-id }
      {
        craft-id: craft-id,
        verifier: caller,
        authenticity-score: authenticity-score,
        comments: comments,
        verification-block: stacks-block-height,
        status: STATUS-VERIFIED
      }
    )
    ;; Update craft verification list
    (let (
      (current-verifications (default-to (list) (get verification-ids (map-get? craft-verifications { craft-id: craft-id }))))
      (new-verifications (unwrap! (as-max-len? (append current-verifications verification-id) u50) ERR-INVALID-PARAMETERS))
    )
      (map-set craft-verifications { craft-id: craft-id } { verification-ids: new-verifications })
    )
    ;; Update craft verification count
    (update-craft-verification-status craft-id)
    ;; Update counters
    (var-set next-verification-id (+ verification-id u1))
    (var-set platform-treasury (+ (var-get platform-treasury) VERIFICATION-FEE))
    (print { event: "craft-verified", craft-id: craft-id, verification-id: verification-id, verifier: caller })
    (ok verification-id)
  )
)

;; Approve artisan (admin function)
(define-public (approve-artisan (artisan-id uint))
  (let (
    (artisan-data (unwrap! (map-get? artisans { artisan-id: artisan-id }) ERR-NOT-FOUND))
  )
    ;; Only contract owner can approve
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-UNAUTHORIZED)
    ;; Update artisan status
    (map-set artisans
      { artisan-id: artisan-id }
      (merge artisan-data { status: STATUS-VERIFIED })
    )
    (print { event: "artisan-approved", artisan-id: artisan-id })
    (ok true)
  )
)

;; Add qualified verifier (admin function)
(define-public (add-verifier (verifier principal) (expertise-categories (list 8 uint)))
  (begin
    ;; Only contract owner can add verifiers
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-UNAUTHORIZED)
    (asserts! (is-none (map-get? verified-verifiers { verifier: verifier })) ERR-ALREADY-EXISTS)
    ;; Create verifier record
    (map-set verified-verifiers
      { verifier: verifier }
      {
        expertise-categories: expertise-categories,
        verification-count: u0,
        reputation: u100,
        approved-by: CONTRACT-OWNER,
        approval-block: stacks-block-height
      }
    )
    (print { event: "verifier-added", verifier: verifier })
    (ok true)
  )
)

;; ===================================
;; READ-ONLY FUNCTIONS
;; ===================================

;; Get artisan by ID
(define-read-only (get-artisan (artisan-id uint))
  (map-get? artisans { artisan-id: artisan-id })
)

;; Get artisan by principal
(define-read-only (get-artisan-by-principal (owner principal))
  (match (map-get? principal-to-artisan { owner: owner })
    artisan-info (map-get? artisans { artisan-id: (get artisan-id artisan-info) })
    none
  )
)

;; Get craft by ID
(define-read-only (get-craft (craft-id uint))
  (map-get? crafts { craft-id: craft-id })
)

;; Get verification by ID
(define-read-only (get-verification (verification-id uint))
  (map-get? verifications { verification-id: verification-id })
)

;; Get craft verifications
(define-read-only (get-craft-verifications (craft-id uint))
  (map-get? craft-verifications { craft-id: craft-id })
)

;; Get verifier info
(define-read-only (get-verifier (verifier principal))
  (map-get? verified-verifiers { verifier: verifier })
)

;; Get platform statistics
(define-read-only (get-platform-stats)
  {
    total-artisans: (var-get total-artisans),
    total-crafts: (var-get total-crafts),
    total-verified-crafts: (var-get total-verified-crafts),
    platform-treasury: (var-get platform-treasury)
  }
)

;; Check if principal is registered artisan
(define-read-only (is-registered-artisan (owner principal))
  (is-some (map-get? principal-to-artisan { owner: owner }))
)

;; ===================================
;; PRIVATE FUNCTIONS
;; ===================================

;; Update artisan craft count
(define-private (update-artisan-craft-count (artisan-id uint))
  (let (
    (artisan-data (unwrap-panic (map-get? artisans { artisan-id: artisan-id })))
    (new-total (+ (get total-crafts artisan-data) u1))
  )
    (map-set artisans
      { artisan-id: artisan-id }
      (merge artisan-data { total-crafts: new-total })
    )
    true
  )
)

;; Update craft verification status
(define-private (update-craft-verification-status (craft-id uint))
  (let (
    (craft-data (unwrap-panic (map-get? crafts { craft-id: craft-id })))
    (verification-count (+ (get verification-count craft-data) u1))
    (new-status (if (>= verification-count u3) STATUS-VERIFIED STATUS-PENDING))
  )
    (map-set crafts
      { craft-id: craft-id }
      (merge craft-data { 
        verification-count: verification-count,
        verification-status: new-status 
      })
    )
    ;; Update global verified crafts count if newly verified
    (if (and (is-eq new-status STATUS-VERIFIED) (is-eq (get verification-status craft-data) STATUS-PENDING))
      (var-set total-verified-crafts (+ (var-get total-verified-crafts) u1))
      true
    )
    true
  )
)
