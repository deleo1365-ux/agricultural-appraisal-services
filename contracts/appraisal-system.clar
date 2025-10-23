;; Agricultural Appraisal Services Platform
;; Valuation system for property assessment, income analysis, market research, and report generation

(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-invalid-value (err u103))

(define-map property-assessments
  { assessment-id: uint }
  {
    property-location: (string-utf8 150),
    acreage: uint,
    land-type: (string-ascii 30),
    assessed-value: uint,
    appraiser: principal,
    assessment-date: uint,
    status: (string-ascii 20)
  }
)

(define-map income-analyses
  { analysis-id: uint }
  {
    property-id: uint,
    annual-revenue: uint,
    operating-expenses: uint,
    net-income: int,
    cap-rate: uint,
    analyst: principal,
    analysis-date: uint
  }
)

(define-map market-research
  { research-id: uint }
  {
    region: (string-utf8 100),
    property-type: (string-ascii 30),
    comparable-sales: uint,
    average-price-per-acre: uint,
    market-trend: (string-ascii 20),
    researcher: principal,
    research-date: uint
  }
)

(define-map appraisal-reports
  { report-id: uint }
  {
    assessment-id: uint,
    final-valuation: uint,
    report-summary: (string-utf8 300),
    appraiser: principal,
    client: principal,
    completion-date: uint,
    status: (string-ascii 20)
  }
)

(define-data-var assessment-nonce uint u0)
(define-data-var analysis-nonce uint u0)
(define-data-var research-nonce uint u0)
(define-data-var report-nonce uint u0)

(define-read-only (get-property-assessment (assessment-id uint))
  (map-get? property-assessments { assessment-id: assessment-id })
)

(define-read-only (get-income-analysis (analysis-id uint))
  (map-get? income-analyses { analysis-id: analysis-id })
)

(define-read-only (get-market-research (research-id uint))
  (map-get? market-research { research-id: research-id })
)

(define-read-only (get-appraisal-report (report-id uint))
  (map-get? appraisal-reports { report-id: report-id })
)

(define-public (create-property-assessment
  (property-location (string-utf8 150))
  (acreage uint)
  (land-type (string-ascii 30))
  (assessed-value uint))
  (let
    ((assessment-id (+ (var-get assessment-nonce) u1)))
    (asserts! (> acreage u0) err-invalid-value)
    (asserts! (> assessed-value u0) err-invalid-value)
    (map-set property-assessments
      { assessment-id: assessment-id }
      {
        property-location: property-location,
        acreage: acreage,
        land-type: land-type,
        assessed-value: assessed-value,
        appraiser: tx-sender,
        assessment-date: stacks-block-height,
        status: "draft"
      }
    )
    (var-set assessment-nonce assessment-id)
    (ok assessment-id)
  )
)

(define-public (update-assessment-status (assessment-id uint) (new-status (string-ascii 20)))
  (let
    ((assessment (unwrap! (get-property-assessment assessment-id) err-not-found)))
    (asserts! (or (is-eq tx-sender contract-owner) (is-eq tx-sender (get appraiser assessment))) err-unauthorized)
    (map-set property-assessments
      { assessment-id: assessment-id }
      (merge assessment { status: new-status })
    )
    (ok true)
  )
)

(define-public (perform-income-analysis
  (property-id uint)
  (annual-revenue uint)
  (operating-expenses uint)
  (net-income int)
  (cap-rate uint))
  (let
    ((analysis-id (+ (var-get analysis-nonce) u1)))
    (asserts! (is-some (get-property-assessment property-id)) err-not-found)
    (map-set income-analyses
      { analysis-id: analysis-id }
      {
        property-id: property-id,
        annual-revenue: annual-revenue,
        operating-expenses: operating-expenses,
        net-income: net-income,
        cap-rate: cap-rate,
        analyst: tx-sender,
        analysis-date: stacks-block-height
      }
    )
    (var-set analysis-nonce analysis-id)
    (ok analysis-id)
  )
)

(define-public (conduct-market-research
  (region (string-utf8 100))
  (property-type (string-ascii 30))
  (comparable-sales uint)
  (average-price-per-acre uint)
  (market-trend (string-ascii 20)))
  (let
    ((research-id (+ (var-get research-nonce) u1)))
    (map-set market-research
      { research-id: research-id }
      {
        region: region,
        property-type: property-type,
        comparable-sales: comparable-sales,
        average-price-per-acre: average-price-per-acre,
        market-trend: market-trend,
        researcher: tx-sender,
        research-date: stacks-block-height
      }
    )
    (var-set research-nonce research-id)
    (ok research-id)
  )
)

(define-public (generate-appraisal-report
  (assessment-id uint)
  (final-valuation uint)
  (report-summary (string-utf8 300))
  (client principal))
  (let
    ((report-id (+ (var-get report-nonce) u1))
     (assessment (unwrap! (get-property-assessment assessment-id) err-not-found)))
    (asserts! (or (is-eq tx-sender contract-owner) (is-eq tx-sender (get appraiser assessment))) err-unauthorized)
    (asserts! (> final-valuation u0) err-invalid-value)
    (map-set appraisal-reports
      { report-id: report-id }
      {
        assessment-id: assessment-id,
        final-valuation: final-valuation,
        report-summary: report-summary,
        appraiser: tx-sender,
        client: client,
        completion-date: stacks-block-height,
        status: "completed"
      }
    )
    (var-set report-nonce report-id)
    (ok report-id)
  )
)

(define-public (update-report-status (report-id uint) (new-status (string-ascii 20)))
  (let
    ((report (unwrap! (get-appraisal-report report-id) err-not-found)))
    (asserts! (or (is-eq tx-sender contract-owner) (is-eq tx-sender (get appraiser report))) err-unauthorized)
    (map-set appraisal-reports
      { report-id: report-id }
      (merge report { status: new-status })
    )
    (ok true)
  )
)

