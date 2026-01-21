;; title: GenomicNutrition
;; version: 1.0.0
;; summary: Personalized nutrition protocol for genetic diet optimization
;; description: A smart contract for minting nutrition derivatives tied to genetic profiles,
;;              metabolic profiling, and individualized wellness food innovation.

;; ============================================
;; TRAITS
;; ============================================

;; ============================================
;; TOKEN DEFINITIONS
;; ============================================

;; Non-fungible token for nutrition protocol derivatives
(define-non-fungible-token nutrition-derivative uint)

;; Fungible token for wellness rewards
(define-fungible-token wellness-token)

;; ============================================
;; CONSTANTS
;; ============================================

;; Contract owner
(define-constant CONTRACT_OWNER tx-sender)

;; Error codes
(define-constant ERR_NOT_AUTHORIZED (err u100))
(define-constant ERR_INVALID_PROFILE (err u101))
(define-constant ERR_PROFILE_EXISTS (err u102))
(define-constant ERR_PROFILE_NOT_FOUND (err u103))
(define-constant ERR_DERIVATIVE_NOT_FOUND (err u104))
(define-constant ERR_INVALID_METABOLIC_SCORE (err u105))
(define-constant ERR_INSUFFICIENT_BALANCE (err u106))
(define-constant ERR_TRANSFER_FAILED (err u107))
(define-constant ERR_INVALID_GENETIC_HASH (err u108))
(define-constant ERR_ALREADY_VERIFIED (err u109))
(define-constant ERR_NOT_VERIFIED (err u110))

;; Protocol constants
(define-constant INITIAL_WELLNESS_REWARD u100)
(define-constant VERIFICATION_REWARD u50)
(define-constant MAX_METABOLIC_SCORE u100)
(define-constant MIN_METABOLIC_SCORE u1)

;; ============================================
;; DATA VARIABLES
;; ============================================

;; Counter for derivative token IDs
(define-data-var derivative-counter uint u0)

;; Total registered genetic profiles
(define-data-var total-profiles uint u0)

;; Protocol paused state
(define-data-var protocol-paused bool false)

;; ============================================
;; DATA MAPS
;; ============================================

;; Genetic profile storage - maps user principal to their genetic profile
(define-map genetic-profiles
    principal
    {
        genetic-hash: (buff 32),
        metabolic-score: uint,
        diet-type: (string-ascii 50),
        created-at: uint,
        last-updated: uint,
        is-verified: bool
    }
)

;; Nutrition derivative metadata
(define-map derivative-metadata
    uint
    {
        owner: principal,
        genetic-hash: (buff 32),
        nutrition-plan: (string-ascii 100),
        optimization-level: uint,
        created-at: uint,
        wellness-score: uint
    }
)

;; Authorized verifiers who can verify genetic profiles
(define-map authorized-verifiers principal bool)

;; User wellness statistics
(define-map wellness-stats
    principal
    {
        total-derivatives: uint,
        total-rewards-earned: uint,
        verification-count: uint
    }
)

;; ============================================
;; PRIVATE FUNCTIONS
;; ============================================

;; Check if caller is contract owner
(define-private (is-contract-owner)
    (is-eq tx-sender CONTRACT_OWNER)
)

;; Check if caller is authorized verifier
(define-private (is-authorized-verifier (verifier principal))
    (default-to false (map-get? authorized-verifiers verifier))
)

;; Validate metabolic score range
(define-private (is-valid-metabolic-score (score uint))
    (and (>= score MIN_METABOLIC_SCORE) (<= score MAX_METABOLIC_SCORE))
)

;; Increment derivative counter and return new value
(define-private (get-next-derivative-id)
    (let ((current-id (var-get derivative-counter)))
        (var-set derivative-counter (+ current-id u1))
        (+ current-id u1)
    )
)

;; Update wellness stats for a user
(define-private (update-wellness-stats (user principal) (reward uint))
    (let ((current-stats (default-to
            { total-derivatives: u0, total-rewards-earned: u0, verification-count: u0 }
            (map-get? wellness-stats user))))
        (map-set wellness-stats user
            {
                total-derivatives: (+ (get total-derivatives current-stats) u1),
                total-rewards-earned: (+ (get total-rewards-earned current-stats) reward),
                verification-count: (get verification-count current-stats)
            }
        )
    )
)

;; ============================================
;; PUBLIC FUNCTIONS
;; ============================================

;; Register a new genetic profile
(define-public (register-genetic-profile
    (genetic-hash (buff 32))
    (metabolic-score uint)
    (diet-type (string-ascii 50)))
    (let ((caller tx-sender))
        ;; Check protocol is not paused
        (asserts! (not (var-get protocol-paused)) ERR_NOT_AUTHORIZED)
        ;; Check profile doesn't already exist
        (asserts! (is-none (map-get? genetic-profiles caller)) ERR_PROFILE_EXISTS)
        ;; Validate genetic hash is not empty
        (asserts! (> (len genetic-hash) u0) ERR_INVALID_GENETIC_HASH)
        ;; Validate metabolic score
        (asserts! (is-valid-metabolic-score metabolic-score) ERR_INVALID_METABOLIC_SCORE)

        ;; Store the genetic profile
        (map-set genetic-profiles caller
            {
                genetic-hash: genetic-hash,
                metabolic-score: metabolic-score,
                diet-type: diet-type,
                created-at: stacks-block-height,
                last-updated: stacks-block-height,
                is-verified: false
            }
        )

        ;; Increment total profiles
        (var-set total-profiles (+ (var-get total-profiles) u1))

        ;; Initialize wellness stats
        (map-set wellness-stats caller
            {
                total-derivatives: u0,
                total-rewards-earned: u0,
                verification-count: u0
            }
        )

        ;; Mint initial wellness tokens as reward
        (try! (ft-mint? wellness-token INITIAL_WELLNESS_REWARD caller))

        (ok true)
    )
)

;; Mint a nutrition derivative NFT
(define-public (mint-nutrition-derivative
    (nutrition-plan (string-ascii 100))
    (optimization-level uint))
    (let (
        (caller tx-sender)
        (new-id (get-next-derivative-id))
        (profile (unwrap! (map-get? genetic-profiles caller) ERR_PROFILE_NOT_FOUND))
    )
        ;; Check protocol is not paused
        (asserts! (not (var-get protocol-paused)) ERR_NOT_AUTHORIZED)
        ;; Check profile is verified
        (asserts! (get is-verified profile) ERR_NOT_VERIFIED)
        ;; Validate optimization level (1-10)
        (asserts! (and (>= optimization-level u1) (<= optimization-level u10)) ERR_INVALID_PROFILE)

        ;; Mint the NFT
        (try! (nft-mint? nutrition-derivative new-id caller))

        ;; Store derivative metadata
        (map-set derivative-metadata new-id
            {
                owner: caller,
                genetic-hash: (get genetic-hash profile),
                nutrition-plan: nutrition-plan,
                optimization-level: optimization-level,
                created-at: stacks-block-height,
                wellness-score: (* (get metabolic-score profile) optimization-level)
            }
        )

        ;; Update wellness stats
        (update-wellness-stats caller u0)

        (ok new-id)
    )
)

;; Transfer a nutrition derivative to another user
(define-public (transfer-derivative (derivative-id uint) (recipient principal))
    (let (
        (caller tx-sender)
        (metadata (unwrap! (map-get? derivative-metadata derivative-id) ERR_DERIVATIVE_NOT_FOUND))
    )
        ;; Check caller is the owner
        (asserts! (is-eq (get owner metadata) caller) ERR_NOT_AUTHORIZED)
        ;; Check recipient has a verified profile
        (asserts! (is-some (map-get? genetic-profiles recipient)) ERR_PROFILE_NOT_FOUND)

        ;; Transfer the NFT
        (try! (nft-transfer? nutrition-derivative derivative-id caller recipient))

        ;; Update metadata with new owner
        (map-set derivative-metadata derivative-id
            (merge metadata { owner: recipient })
        )

        (ok true)
    )
)

;; Update metabolic profile data
(define-public (update-metabolic-data (new-metabolic-score uint) (new-diet-type (string-ascii 50)))
    (let (
        (caller tx-sender)
        (profile (unwrap! (map-get? genetic-profiles caller) ERR_PROFILE_NOT_FOUND))
    )
        ;; Validate metabolic score
        (asserts! (is-valid-metabolic-score new-metabolic-score) ERR_INVALID_METABOLIC_SCORE)

        ;; Update the profile
        (map-set genetic-profiles caller
            (merge profile {
                metabolic-score: new-metabolic-score,
                diet-type: new-diet-type,
                last-updated: stacks-block-height
            })
        )

        (ok true)
    )
)

;; Verify a genetic profile (only authorized verifiers)
(define-public (verify-genetic-profile (user principal))
    (let (
        (caller tx-sender)
        (profile (unwrap! (map-get? genetic-profiles user) ERR_PROFILE_NOT_FOUND))
    )
        ;; Check caller is authorized verifier
        (asserts! (is-authorized-verifier caller) ERR_NOT_AUTHORIZED)
        ;; Check profile is not already verified
        (asserts! (not (get is-verified profile)) ERR_ALREADY_VERIFIED)

        ;; Update profile to verified
        (map-set genetic-profiles user
            (merge profile { is-verified: true })
        )

        ;; Reward the user with wellness tokens
        (try! (ft-mint? wellness-token VERIFICATION_REWARD user))

        ;; Update verifier stats
        (let ((verifier-stats (default-to
                { total-derivatives: u0, total-rewards-earned: u0, verification-count: u0 }
                (map-get? wellness-stats caller))))
            (map-set wellness-stats caller
                (merge verifier-stats { verification-count: (+ (get verification-count verifier-stats) u1) })
            )
        )

        (ok true)
    )
)

;; Add authorized verifier (owner only)
(define-public (add-verifier (verifier principal))
    (begin
        (asserts! (is-contract-owner) ERR_NOT_AUTHORIZED)
        (map-set authorized-verifiers verifier true)
        (ok true)
    )
)

;; Remove authorized verifier (owner only)
(define-public (remove-verifier (verifier principal))
    (begin
        (asserts! (is-contract-owner) ERR_NOT_AUTHORIZED)
        (map-delete authorized-verifiers verifier)
        (ok true)
    )
)

;; Pause/unpause protocol (owner only)
(define-public (set-protocol-paused (paused bool))
    (begin
        (asserts! (is-contract-owner) ERR_NOT_AUTHORIZED)
        (var-set protocol-paused paused)
        (ok true)
    )
)

;; Transfer wellness tokens
(define-public (transfer-wellness-tokens (amount uint) (recipient principal))
    (let ((caller tx-sender))
        (asserts! (> amount u0) ERR_INSUFFICIENT_BALANCE)
        (try! (ft-transfer? wellness-token amount caller recipient))
        (ok true)
    )
)

;; ============================================
;; READ-ONLY FUNCTIONS
;; ============================================

;; Get genetic profile for a user
(define-read-only (get-genetic-profile (user principal))
    (map-get? genetic-profiles user)
)

;; Get derivative metadata
(define-read-only (get-derivative-info (derivative-id uint))
    (map-get? derivative-metadata derivative-id)
)

;; Get total number of registered profiles
(define-read-only (get-total-profiles)
    (var-get total-profiles)
)

;; Get total number of derivatives minted
(define-read-only (get-total-derivatives)
    (var-get derivative-counter)
)

;; Check if a user has a verified profile
(define-read-only (is-profile-verified (user principal))
    (match (map-get? genetic-profiles user)
        profile (get is-verified profile)
        false
    )
)

;; Get wellness token balance
(define-read-only (get-wellness-balance (user principal))
    (ft-get-balance wellness-token user)
)

;; Get wellness stats for a user
(define-read-only (get-wellness-stats (user principal))
    (map-get? wellness-stats user)
)

;; Check if address is authorized verifier
(define-read-only (is-verifier (address principal))
    (is-authorized-verifier address)
)

;; Get protocol paused state
(define-read-only (is-protocol-paused)
    (var-get protocol-paused)
)

;; Get derivative owner
(define-read-only (get-derivative-owner (derivative-id uint))
    (nft-get-owner? nutrition-derivative derivative-id)
)

;; Calculate wellness score for a user based on their profile and derivatives
(define-read-only (calculate-wellness-score (user principal))
    (match (map-get? genetic-profiles user)
        profile
            (let ((stats (default-to
                    { total-derivatives: u0, total-rewards-earned: u0, verification-count: u0 }
                    (map-get? wellness-stats user))))
                (ok (+
                    (get metabolic-score profile)
                    (* (get total-derivatives stats) u10)
                ))
            )
        ERR_PROFILE_NOT_FOUND
    )
)
