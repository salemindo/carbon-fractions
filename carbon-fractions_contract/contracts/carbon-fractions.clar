;; title: carbon-fractions
;; version: 1.0.0
;; summary: A smart contract enabling fractional ownership and trading of high-value carbon offset projects
;; description: This contract allows users to create carbon offset projects, mint fractional tokens representing
;;              ownership shares, and trade these fractions on a decentralized marketplace.

;; traits
;; Note: SIP-010 trait implementation for fungible tokens
;; The trait is implemented through the public functions below

;; token definitions
(define-fungible-token carbon-fraction)

;; constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-token-owner (err u101))
(define-constant err-insufficient-balance (err u102))
(define-constant err-project-not-found (err u103))
(define-constant err-project-already-exists (err u104))
(define-constant err-invalid-amount (err u105))
(define-constant err-project-not-verified (err u106))
(define-constant err-listing-not-found (err u107))
(define-constant err-cannot-buy-own-listing (err u108))
(define-constant err-insufficient-payment (err u109))
(define-constant err-project-inactive (err u110))

;; data vars
(define-data-var project-nonce uint u0)
(define-data-var listing-nonce uint u0)

;; data maps

;; Project data structure
(define-map projects
    { project-id: uint }
    {
        name: (string-ascii 100),
        description: (string-utf8 500),
        total-fractions: uint,
        fractions-available: uint,
        price-per-fraction: uint,
        owner: principal,
        verified: bool,
        active: bool,
        carbon-tons: uint,
        location: (string-ascii 100),
        created-at: uint
    }
)

;; User holdings per project
(define-map project-holdings
    { project-id: uint, holder: principal }
    { fractions: uint }
)

;; Marketplace listings
(define-map marketplace-listings
    { listing-id: uint }
    {
        project-id: uint,
        seller: principal,
        fractions-amount: uint,
        price-per-fraction: uint,
        active: bool
    }
)

;; SIP-010 trait implementations

(define-public (transfer (amount uint) (sender principal) (recipient principal) (memo (optional (buff 34))))
    (begin
        (asserts! (is-eq tx-sender sender) err-not-token-owner)
        (try! (ft-transfer? carbon-fraction amount sender recipient))
        (match memo to-print (print to-print) 0x)
        (ok true)
    )
)

(define-read-only (get-name)
    (ok "Carbon Fractions")
)

(define-read-only (get-symbol)
    (ok "CFRX")
)

(define-read-only (get-decimals)
    (ok u0)
)

(define-read-only (get-balance (who principal))
    (ok (ft-get-balance carbon-fraction who))
)

(define-read-only (get-total-supply)
    (ok (ft-get-supply carbon-fraction))
)

(define-read-only (get-token-uri)
    (ok (some u"https://carbon-fractions.io/metadata"))
)

;; Administrative functions

;; Create a new carbon offset project
(define-public (create-project
    (name (string-ascii 100))
    (description (string-utf8 500))
    (total-fractions uint)
    (price-per-fraction uint)
    (carbon-tons uint)
    (location (string-ascii 100)))
    (let
        (
            (project-id (+ (var-get project-nonce) u1))
        )
        (asserts! (> total-fractions u0) err-invalid-amount)
        (asserts! (> price-per-fraction u0) err-invalid-amount)
        (asserts! (> carbon-tons u0) err-invalid-amount)

        ;; Create project entry
        (map-set projects
            { project-id: project-id }
            {
                name: name,
                description: description,
                total-fractions: total-fractions,
                fractions-available: total-fractions,
                price-per-fraction: price-per-fraction,
                owner: tx-sender,
                verified: false,
                active: true,
                carbon-tons: carbon-tons,
                location: location,
                created-at: stacks-block-height
            }
        )

        ;; Mint tokens to project owner
        (try! (ft-mint? carbon-fraction total-fractions tx-sender))

        ;; Initialize owner's holdings
        (map-set project-holdings
            { project-id: project-id, holder: tx-sender }
            { fractions: total-fractions }
        )

        (var-set project-nonce project-id)
        (ok project-id)
    )
)

;; Verify a project (only contract owner can do this)
(define-public (verify-project (project-id uint))
    (let
        (
            (project (unwrap! (map-get? projects { project-id: project-id }) err-project-not-found))
        )
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)

        (map-set projects
            { project-id: project-id }
            (merge project { verified: true })
        )
        (ok true)
    )
)

;; Toggle project active status (project owner only)
(define-public (toggle-project-status (project-id uint))
    (let
        (
            (project (unwrap! (map-get? projects { project-id: project-id }) err-project-not-found))
        )
        (asserts! (is-eq tx-sender (get owner project)) err-not-token-owner)

        (map-set projects
            { project-id: project-id }
            (merge project { active: (not (get active project)) })
        )
        (ok true)
    )
)

;; Marketplace functions

;; Create a marketplace listing to sell fractions
(define-public (create-listing
    (project-id uint)
    (fractions-amount uint)
    (price-per-fraction uint))
    (let
        (
            (listing-id (+ (var-get listing-nonce) u1))
            (project (unwrap! (map-get? projects { project-id: project-id }) err-project-not-found))
            (current-holdings (default-to { fractions: u0 }
                (map-get? project-holdings { project-id: project-id, holder: tx-sender })))
        )
        (asserts! (get verified project) err-project-not-verified)
        (asserts! (get active project) err-project-inactive)
        (asserts! (>= (get fractions current-holdings) fractions-amount) err-insufficient-balance)
        (asserts! (> fractions-amount u0) err-invalid-amount)
        (asserts! (> price-per-fraction u0) err-invalid-amount)

        ;; Create listing
        (map-set marketplace-listings
            { listing-id: listing-id }
            {
                project-id: project-id,
                seller: tx-sender,
                fractions-amount: fractions-amount,
                price-per-fraction: price-per-fraction,
                active: true
            }
        )

        (var-set listing-nonce listing-id)
        (ok listing-id)
    )
)

;; Buy fractions from a marketplace listing
(define-public (buy-listing (listing-id uint) (fractions-to-buy uint))
    (let
        (
            (listing (unwrap! (map-get? marketplace-listings { listing-id: listing-id }) err-listing-not-found))
            (project-id (get project-id listing))
            (seller (get seller listing))
            (total-cost (* fractions-to-buy (get price-per-fraction listing)))
            (seller-holdings (default-to { fractions: u0 }
                (map-get? project-holdings { project-id: project-id, holder: seller })))
            (buyer-holdings (default-to { fractions: u0 }
                (map-get? project-holdings { project-id: project-id, holder: tx-sender })))
        )
        (asserts! (get active listing) err-listing-not-found)
        (asserts! (not (is-eq tx-sender seller)) err-cannot-buy-own-listing)
        (asserts! (<= fractions-to-buy (get fractions-amount listing)) err-insufficient-balance)
        (asserts! (>= (get fractions seller-holdings) fractions-to-buy) err-insufficient-balance)
        (asserts! (> fractions-to-buy u0) err-invalid-amount)

        ;; Transfer STX from buyer to seller
        (try! (stx-transfer? total-cost tx-sender seller))

        ;; Transfer carbon fraction tokens
        (try! (ft-transfer? carbon-fraction fractions-to-buy seller tx-sender))

        ;; Update seller holdings
        (map-set project-holdings
            { project-id: project-id, holder: seller }
            { fractions: (- (get fractions seller-holdings) fractions-to-buy) }
        )

        ;; Update buyer holdings
        (map-set project-holdings
            { project-id: project-id, holder: tx-sender }
            { fractions: (+ (get fractions buyer-holdings) fractions-to-buy) }
        )

        ;; Update or close listing
        (if (is-eq fractions-to-buy (get fractions-amount listing))
            ;; Close listing if all fractions sold
            (map-set marketplace-listings
                { listing-id: listing-id }
                (merge listing { active: false, fractions-amount: u0 })
            )
            ;; Update listing with remaining fractions
            (map-set marketplace-listings
                { listing-id: listing-id }
                (merge listing { fractions-amount: (- (get fractions-amount listing) fractions-to-buy) })
            )
        )

        (ok true)
    )
)

;; Cancel a marketplace listing
(define-public (cancel-listing (listing-id uint))
    (let
        (
            (listing (unwrap! (map-get? marketplace-listings { listing-id: listing-id }) err-listing-not-found))
        )
        (asserts! (is-eq tx-sender (get seller listing)) err-not-token-owner)
        (asserts! (get active listing) err-listing-not-found)

        (map-set marketplace-listings
            { listing-id: listing-id }
            (merge listing { active: false })
        )
        (ok true)
    )
)

;; Direct transfer of fractions between users
(define-public (transfer-fractions
    (project-id uint)
    (amount uint)
    (recipient principal))
    (let
        (
            (sender-holdings (default-to { fractions: u0 }
                (map-get? project-holdings { project-id: project-id, holder: tx-sender })))
            (recipient-holdings (default-to { fractions: u0 }
                (map-get? project-holdings { project-id: project-id, holder: recipient })))
            (project (unwrap! (map-get? projects { project-id: project-id }) err-project-not-found))
        )
        (asserts! (>= (get fractions sender-holdings) amount) err-insufficient-balance)
        (asserts! (> amount u0) err-invalid-amount)

        ;; Transfer tokens
        (try! (ft-transfer? carbon-fraction amount tx-sender recipient))

        ;; Update sender holdings
        (map-set project-holdings
            { project-id: project-id, holder: tx-sender }
            { fractions: (- (get fractions sender-holdings) amount) }
        )

        ;; Update recipient holdings
        (map-set project-holdings
            { project-id: project-id, holder: recipient }
            { fractions: (+ (get fractions recipient-holdings) amount) }
        )

        (ok true)
    )
)

;; read only functions

;; Get project details
(define-read-only (get-project (project-id uint))
    (map-get? projects { project-id: project-id })
)

;; Get user's holdings for a specific project
(define-read-only (get-holdings (project-id uint) (holder principal))
    (default-to { fractions: u0 }
        (map-get? project-holdings { project-id: project-id, holder: holder }))
)

;; Get marketplace listing details
(define-read-only (get-listing (listing-id uint))
    (map-get? marketplace-listings { listing-id: listing-id })
)

;; Get current project nonce (total projects created)
(define-read-only (get-project-count)
    (var-get project-nonce)
)

;; Get current listing nonce (total listings created)
(define-read-only (get-listing-count)
    (var-get listing-nonce)
)

;; Get contract owner
(define-read-only (get-contract-owner)
    contract-owner
)
