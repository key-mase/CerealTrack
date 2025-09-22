
;; title: CerealTrack
;; version: 1.0.0
;; summary: Supply chain tracking smart contract for grain and cereal crop origin verification
;; description: Tracks the complete supply chain journey of grain and cereal crops from farm to consumer,
;;              ensuring transparency, authenticity, and quality verification throughout the process.

;; traits
;;

;; token definitions
;;

;; constants
;;
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_UNAUTHORIZED (err u100))
(define-constant ERR_BATCH_NOT_FOUND (err u101))
(define-constant ERR_INVALID_OWNERSHIP (err u102))
(define-constant ERR_BATCH_ALREADY_EXISTS (err u103))
(define-constant ERR_INVALID_STAGE (err u104))
(define-constant ERR_INVALID_QUALITY_SCORE (err u105))

;; Supply chain stages
(define-constant STAGE_FARM u1)
(define-constant STAGE_PROCESSING u2)
(define-constant STAGE_DISTRIBUTION u3)
(define-constant STAGE_RETAIL u4)
(define-constant STAGE_CONSUMER u5)

;; data vars
;;
(define-data-var next-batch-id uint u1)

;; data maps
;;
;; Main batch information
(define-map batches
    { batch-id: uint }
    {
        crop-type: (string-ascii 50),
        origin-farm: (string-ascii 100),
        farmer-address: principal,
        current-owner: principal,
        current-stage: uint,
        harvest-date: uint,
        quality-score: uint,
        quantity-kg: uint,
        created-at: uint,
        is-verified: bool
    }
)

;; Supply chain tracking - records each stage transition
(define-map supply-chain-events
    { batch-id: uint, event-id: uint }
    {
        stage: uint,
        handler: principal,
        location: (string-ascii 100),
        timestamp: uint,
        notes: (string-ascii 200),
        quality-check: (optional uint)
    }
)

;; Track event count per batch
(define-map batch-event-count
    { batch-id: uint }
    { count: uint }
)

;; Authorized verifiers (can verify batches and quality)
(define-map authorized-verifiers
    { verifier: principal }
    { is-authorized: bool }
)

;; public functions
;;

;; Register a new batch of grain/cereal
(define-public (register-batch
    (crop-type (string-ascii 50))
    (origin-farm (string-ascii 100))
    (farmer-address principal)
    (harvest-date uint)
    (quantity-kg uint)
    (initial-location (string-ascii 100))
)
    (let (
        (batch-id (var-get next-batch-id))
    )
        ;; Validate inputs
        (asserts! (> quantity-kg u0) ERR_INVALID_OWNERSHIP)
        (asserts! (> (len crop-type) u0) ERR_INVALID_OWNERSHIP)
        (asserts! (> (len origin-farm) u0) ERR_INVALID_OWNERSHIP)

        ;; Create batch record
        (map-set batches
            { batch-id: batch-id }
            {
                crop-type: crop-type,
                origin-farm: origin-farm,
                farmer-address: farmer-address,
                current-owner: farmer-address,
                current-stage: STAGE_FARM,
                harvest-date: harvest-date,
                quality-score: u0,
                quantity-kg: quantity-kg,
                created-at: block-height,
                is-verified: false
            }
        )

        ;; Record initial farm event
        (map-set supply-chain-events
            { batch-id: batch-id, event-id: u1 }
            {
                stage: STAGE_FARM,
                handler: farmer-address,
                location: initial-location,
                timestamp: block-height,
                notes: "Batch registered at farm",
                quality-check: none
            }
        )

        ;; Initialize event count
        (map-set batch-event-count
            { batch-id: batch-id }
            { count: u1 }
        )

        ;; Increment next batch ID
        (var-set next-batch-id (+ batch-id u1))

        (ok batch-id)
    )
)

;; Transfer ownership and advance to next supply chain stage
(define-public (transfer-batch
    (batch-id uint)
    (new-owner principal)
    (new-stage uint)
    (location (string-ascii 100))
    (notes (string-ascii 200))
)
    (let (
        (batch-data (unwrap! (map-get? batches { batch-id: batch-id }) ERR_BATCH_NOT_FOUND))
        (current-event-count (default-to { count: u0 } (map-get? batch-event-count { batch-id: batch-id })))
        (new-event-id (+ (get count current-event-count) u1))
    )
        ;; Only current owner can transfer
        (asserts! (is-eq tx-sender (get current-owner batch-data)) ERR_UNAUTHORIZED)

        ;; Validate stage progression (can only advance or stay same)
        (asserts! (>= new-stage (get current-stage batch-data)) ERR_INVALID_STAGE)
        (asserts! (<= new-stage STAGE_CONSUMER) ERR_INVALID_STAGE)

        ;; Update batch ownership and stage
        (map-set batches
            { batch-id: batch-id }
            (merge batch-data {
                current-owner: new-owner,
                current-stage: new-stage
            })
        )

        ;; Record supply chain event
        (map-set supply-chain-events
            { batch-id: batch-id, event-id: new-event-id }
            {
                stage: new-stage,
                handler: new-owner,
                location: location,
                timestamp: block-height,
                notes: notes,
                quality-check: none
            }
        )

        ;; Update event count
        (map-set batch-event-count
            { batch-id: batch-id }
            { count: new-event-id }
        )

        (ok true)
    )
)

;; Add quality check (only authorized verifiers)
(define-public (add-quality-check
    (batch-id uint)
    (quality-score uint)
    (location (string-ascii 100))
    (notes (string-ascii 200))
)
    (let (
        (batch-data (unwrap! (map-get? batches { batch-id: batch-id }) ERR_BATCH_NOT_FOUND))
        (verifier-status (default-to { is-authorized: false } (map-get? authorized-verifiers { verifier: tx-sender })))
        (current-event-count (default-to { count: u0 } (map-get? batch-event-count { batch-id: batch-id })))
        (new-event-id (+ (get count current-event-count) u1))
    )
        ;; Only authorized verifiers can add quality checks
        (asserts! (get is-authorized verifier-status) ERR_UNAUTHORIZED)

        ;; Quality score must be between 1-100
        (asserts! (and (>= quality-score u1) (<= quality-score u100)) ERR_INVALID_QUALITY_SCORE)

        ;; Update batch quality score
        (map-set batches
            { batch-id: batch-id }
            (merge batch-data { quality-score: quality-score })
        )

        ;; Record quality check event
        (map-set supply-chain-events
            { batch-id: batch-id, event-id: new-event-id }
            {
                stage: (get current-stage batch-data),
                handler: tx-sender,
                location: location,
                timestamp: block-height,
                notes: notes,
                quality-check: (some quality-score)
            }
        )

        ;; Update event count
        (map-set batch-event-count
            { batch-id: batch-id }
            { count: new-event-id }
        )

        (ok true)
    )
)

;; Verify batch authenticity (only authorized verifiers)
(define-public (verify-batch (batch-id uint))
    (let (
        (batch-data (unwrap! (map-get? batches { batch-id: batch-id }) ERR_BATCH_NOT_FOUND))
        (verifier-status (default-to { is-authorized: false } (map-get? authorized-verifiers { verifier: tx-sender })))
    )
        ;; Only authorized verifiers can verify batches
        (asserts! (get is-authorized verifier-status) ERR_UNAUTHORIZED)

        ;; Mark batch as verified
        (map-set batches
            { batch-id: batch-id }
            (merge batch-data { is-verified: true })
        )

        (ok true)
    )
)

;; Authorize/deauthorize verifiers (only contract owner)
(define-public (set-verifier-authorization (verifier principal) (authorized bool))
    (begin
        (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
        (map-set authorized-verifiers
            { verifier: verifier }
            { is-authorized: authorized }
        )
        (ok true)
    )
)

;; read only functions
;;

;; Get batch information
(define-read-only (get-batch (batch-id uint))
    (map-get? batches { batch-id: batch-id })
)

;; Get supply chain event
(define-read-only (get-supply-chain-event (batch-id uint) (event-id uint))
    (map-get? supply-chain-events { batch-id: batch-id, event-id: event-id })
)

;; Get all events for a batch (up to event count)
(define-read-only (get-batch-event-count (batch-id uint))
    (map-get? batch-event-count { batch-id: batch-id })
)

;; Check if verifier is authorized
(define-read-only (is-verifier-authorized (verifier principal))
    (default-to false (get is-authorized (map-get? authorized-verifiers { verifier: verifier })))
)

;; Get current batch ID counter
(define-read-only (get-next-batch-id)
    (var-get next-batch-id)
)

;; Verify batch origin and authenticity
(define-read-only (verify-batch-origin (batch-id uint))
    (match (map-get? batches { batch-id: batch-id })
        batch (some {
            origin-farm: (get origin-farm batch),
            farmer-address: (get farmer-address batch),
            harvest-date: (get harvest-date batch),
            is-verified: (get is-verified batch),
            quality-score: (get quality-score batch)
        })
        none
    )
)

;; Get batch supply chain summary
(define-read-only (get-supply-chain-summary (batch-id uint))
    (match (map-get? batches { batch-id: batch-id })
        batch (some {
            batch-id: batch-id,
            crop-type: (get crop-type batch),
            current-stage: (get current-stage batch),
            current-owner: (get current-owner batch),
            quality-score: (get quality-score batch),
            is-verified: (get is-verified batch),
            created-at: (get created-at batch)
        })
        none
    )
)

;; private functions
;;

