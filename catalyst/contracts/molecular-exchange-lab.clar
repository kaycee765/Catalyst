;; Molecular Exchange Protocol
;; Version 10: Chemistry and molecular-themed design

;; Laboratory Authority
(define-constant lab-director tx-sender)
(define-constant molecular-err-access-restricted (err u1100))
(define-constant molecular-err-reagent-depleted (err u1101))
(define-constant molecular-err-concentration-invalid (err u1102))
(define-constant molecular-err-reaction-yield-low (err u1103))
(define-constant molecular-err-compound-mismatch (err u1104))
(define-constant molecular-err-synthesis-failed (err u1105))
(define-constant molecular-err-reactor-active (err u1106))
(define-constant molecular-err-reactor-offline (err u1107))

;; Molecular Reservoir Concentrations
(define-data-var molecular-reservoir-alpha uint u0)
(define-data-var molecular-reservoir-beta uint u0)
(define-data-var catalyst-particles uint u0)
(define-data-var reactor-operational bool false)

;; Beta Compound Registry
(define-data-var beta-compound-registry principal .token)

;; Catalyst Particle Distribution
(define-map catalyst-distribution principal uint)

;; Reaction History Database
(define-map reaction-database 
  { reaction-id: uint }
  { 
    chemist: principal,
    alpha-consumed: uint,
    beta-synthesized: uint,
    alpha-synthesized: uint,
    beta-consumed: uint,
    reaction-timestamp: uint
  }
)

(define-data-var reaction-id-counter uint u0)

;; Molecular Compound Interface
(define-trait molecular-compound
  (
    (transfer (uint principal principal (optional (buff 34))) (response bool uint))
    (get-name () (response (string-ascii 32) uint))
    (get-symbol () (response (string-ascii 32) uint))
    (get-decimals () (response uint uint))
    (get-balance (principal) (response uint uint))
    (get-total-supply () (response uint uint))
    (get-token-uri () (response (optional (string-utf8 256)) uint))
  )
)

;; Laboratory Utilities

;; Calculate minimum catalyst yield
(define-private (calculate-min-catalyst-yield (yield-alpha uint) (yield-beta uint))
  (if (< yield-alpha yield-beta) yield-alpha yield-beta))

;; Molecular Analysis Functions

(define-read-only (analyze-reservoir-concentrations)
  {
    alpha-concentration: (var-get molecular-reservoir-alpha),
    beta-concentration: (var-get molecular-reservoir-beta)
  }
)

(define-read-only (analyze-catalyst-particles (researcher principal))
  (default-to u0 (map-get? catalyst-distribution researcher))
)

(define-read-only (analyze-total-catalyst-particles)
  (var-get catalyst-particles)
)

(define-read-only (analyze-reactor-status)
  (var-get reactor-operational)
)

(define-read-only (analyze-beta-compound-registry)
  (var-get beta-compound-registry)
)

;; Molecular Reaction Kinetics (0.3% activation energy loss)
(define-read-only (calculate-reaction-yield (reactant-amount uint) (reactant-reservoir uint) (product-reservoir uint))
  (if (or (is-eq reactant-amount u0) (is-eq reactant-reservoir u0) (is-eq product-reservoir u0))
    u0
    (let (
      (activated-reactant (* reactant-amount u997))
      (yield-numerator (* activated-reactant product-reservoir))
      (yield-denominator (+ (* reactant-reservoir u1000) activated-reactant))
    )
    (/ yield-numerator yield-denominator)))
)

(define-read-only (calculate-required-reactant (product-yield uint) (reactant-reservoir uint) (product-reservoir uint))
  (if (or (is-eq product-yield u0) (is-eq reactant-reservoir u0) (is-eq product-reservoir u0))
    u0
    (let (
      (reactant-numerator (* (* reactant-reservoir product-yield) u1000))
      (reactant-denominator (* (- product-reservoir product-yield) u997))
    )
    (+ (/ reactant-numerator reactant-denominator) u1)))
)

(define-read-only (calculate-catalyst-stoichiometry (compound-amount uint) (compound-reservoir uint) (paired-reservoir uint))
  (if (is-eq compound-reservoir u0)
    u0
    (/ (* compound-amount paired-reservoir) compound-reservoir))
)

;; Laboratory Operations

(define-public (initialize-reactor (compound-interface <molecular-compound>) (alpha-seed-concentration uint) (beta-seed-concentration uint))
  (let (
    (initial-catalyst-particles (calculate-min-catalyst-yield alpha-seed-concentration beta-seed-concentration))
  )
    (asserts! (not (var-get reactor-operational)) molecular-err-reactor-active)
    (asserts! (> alpha-seed-concentration u0) molecular-err-concentration-invalid)
    (asserts! (> beta-seed-concentration u0) molecular-err-concentration-invalid)
    (asserts! (> initial-catalyst-particles u0) molecular-err-reagent-depleted)
    
    (var-set beta-compound-registry (contract-of compound-interface))
    
    (try! (contract-call? compound-interface transfer beta-seed-concentration tx-sender (as-contract tx-sender) none))
    
    (var-set molecular-reservoir-alpha alpha-seed-concentration)
    (var-set molecular-reservoir-beta beta-seed-concentration)
    (var-set catalyst-particles initial-catalyst-particles)
    (var-set reactor-operational true)
    
    (map-set catalyst-distribution tx-sender initial-catalyst-particles)
    
    (ok initial-catalyst-particles)
  )
)

(define-public (synthesize-catalyst (compound-interface <molecular-compound>) (alpha-reagent uint) (beta-reagent uint) (min-catalyst-yield uint))
  (let (
    (current-alpha-reservoir (var-get molecular-reservoir-alpha))
    (current-beta-reservoir (var-get molecular-reservoir-beta))
    (current-catalyst-supply (var-get catalyst-particles))
    (new-catalyst-particles (calculate-min-catalyst-yield 
                             (/ (* alpha-reagent current-catalyst-supply) current-alpha-reservoir)
                             (/ (* beta-reagent current-catalyst-supply) current-beta-reservoir)))
    (current-researcher-catalyst (analyze-catalyst-particles tx-sender))
  )
    (asserts! (var-get reactor-operational) molecular-err-reactor-offline)
    (asserts! (is-eq (contract-of compound-interface) (var-get beta-compound-registry)) molecular-err-compound-mismatch)
    (asserts! (> alpha-reagent u0) molecular-err-concentration-invalid)
    (asserts! (> beta-reagent u0) molecular-err-concentration-invalid)
    (asserts! (>= new-catalyst-particles min-catalyst-yield) molecular-err-reaction-yield-low)
    
    (try! (contract-call? compound-interface transfer beta-reagent tx-sender (as-contract tx-sender) none))
    
    (var-set molecular-reservoir-alpha (+ current-alpha-reservoir alpha-reagent))
    (var-set molecular-reservoir-beta (+ current-beta-reservoir beta-reagent))
    (var-set catalyst-particles (+ current-catalyst-supply new-catalyst-particles))
    
    (map-set catalyst-distribution tx-sender (+ current-researcher-catalyst new-catalyst-particles))
    
    (ok new-catalyst-particles)
  )
)

(define-public (decompose-catalyst (compound-interface <molecular-compound>) (catalyst-amount uint) (min-alpha-yield uint) (min-beta-yield uint))
  (let (
    (current-alpha-reservoir (var-get molecular-reservoir-alpha))
    (current-beta-reservoir (var-get molecular-reservoir-beta))
    (current-catalyst-supply (var-get catalyst-particles))
    (current-researcher-catalyst (analyze-catalyst-particles tx-sender))
    (alpha-decomposition (/ (* catalyst-amount current-alpha-reservoir) current-catalyst-supply))
    (beta-decomposition (/ (* catalyst-amount current-beta-reservoir) current-catalyst-supply))
  )
    (asserts! (var-get reactor-operational) molecular-err-reactor-offline)
    (asserts! (is-eq (contract-of compound-interface) (var-get beta-compound-registry)) molecular-err-compound-mismatch)
    (asserts! (> catalyst-amount u0) molecular-err-concentration-invalid)
    (asserts! (>= current-researcher-catalyst catalyst-amount) molecular-err-reagent-depleted)
    (asserts! (>= alpha-decomposition min-alpha-yield) molecular-err-reaction-yield-low)
    (asserts! (>= beta-decomposition min-beta-yield) molecular-err-reaction-yield-low)
    
    (var-set molecular-reservoir-alpha (- current-alpha-reservoir alpha-decomposition))
    (var-set molecular-reservoir-beta (- current-beta-reservoir beta-decomposition))
    (var-set catalyst-particles (- current-catalyst-supply catalyst-amount))
    
    (map-set catalyst-distribution tx-sender (- current-researcher-catalyst catalyst-amount))
    
    (try! (as-contract (stx-transfer? alpha-decomposition tx-sender tx-sender)))
    (try! (as-contract (contract-call? compound-interface transfer beta-decomposition tx-sender tx-sender none)))
    
    (ok { alpha: alpha-decomposition, beta: beta-decomposition })
  )
)

(define-public (react-alpha-to-beta (compound-interface <molecular-compound>) (alpha-reactant uint) (min-beta-product uint))
  (let (
    (current-alpha-reservoir (var-get molecular-reservoir-alpha))
    (current-beta-reservoir (var-get molecular-reservoir-beta))
    (beta-product (calculate-reaction-yield alpha-reactant current-alpha-reservoir current-beta-reservoir))
    (reaction-id (var-get reaction-id-counter))
  )
    (asserts! (var-get reactor-operational) molecular-err-reactor-offline)
    (asserts! (is-eq (contract-of compound-interface) (var-get beta-compound-registry)) molecular-err-compound-mismatch)
    (asserts! (> alpha-reactant u0) molecular-err-concentration-invalid)
    (asserts! (>= beta-product min-beta-product) molecular-err-reaction-yield-low)
    (asserts! (< beta-product current-beta-reservoir) molecular-err-reagent-depleted)
    
    (var-set molecular-reservoir-alpha (+ current-alpha-reservoir alpha-reactant))
    (var-set molecular-reservoir-beta (- current-beta-reservoir beta-product))
    
    (try! (as-contract (contract-call? compound-interface transfer beta-product tx-sender tx-sender none)))
    
    (map-set reaction-database 
      { reaction-id: reaction-id }
      { 
        chemist: tx-sender,
        alpha-consumed: alpha-reactant,
        beta-synthesized: beta-product,
        alpha-synthesized: u0,
        beta-consumed: u0,
        reaction-timestamp: block-height
      }
    )
    (var-set reaction-id-counter (+ reaction-id u1))
    
    (ok beta-product)
  )
)

(define-public (react-beta-to-alpha (compound-interface <molecular-compound>) (beta-reactant uint) (min-alpha-product uint))
  (let (
    (current-alpha-reservoir (var-get molecular-reservoir-alpha))
    (current-beta-reservoir (var-get molecular-reservoir-beta))
    (alpha-product (calculate-reaction-yield beta-reactant current-beta-reservoir current-alpha-reservoir))
    (reaction-id (var-get reaction-id-counter))
  )
    (asserts! (var-get reactor-operational) molecular-err-reactor-offline)
    (asserts! (is-eq (contract-of compound-interface) (var-get beta-compound-registry)) molecular-err-compound-mismatch)
    (asserts! (> beta-reactant u0) molecular-err-concentration-invalid)
    (asserts! (>= alpha-product min-alpha-product) molecular-err-reaction-yield-low)
    (asserts! (< alpha-product current-alpha-reservoir) molecular-err-reagent-depleted)
    
    (try! (contract-call? compound-interface transfer beta-reactant tx-sender (as-contract tx-sender) none))
    
    (var-set molecular-reservoir-alpha (- current-alpha-reservoir alpha-product))
    (var-set molecular-reservoir-beta (+ current-beta-reservoir beta-reactant))
    
    (try! (as-contract (stx-transfer? alpha-product tx-sender tx-sender)))
    
    (map-set reaction-database 
      { reaction-id: reaction-id }
      { 
        chemist: tx-sender,
        alpha-consumed: u0,
        beta-synthesized: u0,
        alpha-synthesized: alpha-product,
        beta-consumed: beta-reactant,
        reaction-timestamp: block-height
      }
    )
    (var-set reaction-id-counter (+ reaction-id u1))
    
    (ok alpha-product)
  )
)