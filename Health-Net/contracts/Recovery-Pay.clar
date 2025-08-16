;; MediChain: Decentralized Healthcare Claims & Payment Automation System Smart Contract
;; A comprehensive blockchain-based platform for automating healthcare insurance claims,
;; managing provider-patient relationships, and facilitating transparent payment processing
;; between patients, healthcare providers, and insurance companies with built-in emergency
;; fund capabilities and multi-party verification systems.

;; SYSTEM CONSTANTS & ERROR CODES

;; Core system configuration
(define-constant system-administrator tx-sender)
(define-constant blocks-per-day u144)
(define-constant maximum-string-length u100)
(define-constant maximum-short-string-length u50)
(define-constant maximum-coverage-types u10)
(define-constant maximum-rejection-reason-length u200)

;; Comprehensive error handling system
(define-constant ERR-OWNER-ONLY (err u100))
(define-constant ERR-RESOURCE-NOT-FOUND (err u101))
(define-constant ERR-RESOURCE-ALREADY-EXISTS (err u102))
(define-constant ERR-INSUFFICIENT-BALANCE (err u103))
(define-constant ERR-INVALID-AMOUNT (err u104))
(define-constant ERR-UNAUTHORIZED-ACCESS (err u105))
(define-constant ERR-INVALID-SYSTEM-STATE (err u106))
(define-constant ERR-CLAIM-EXPIRED (err u107))
(define-constant ERR-ALREADY-PROCESSED (err u108))
(define-constant ERR-COVERAGE-LIMIT-EXCEEDED (err u109))
(define-constant ERR-PROVIDER-NOT-VERIFIED (err u110))
(define-constant ERR-INVALID-INPUT-DATA (err u111))
(define-constant ERR-PAYMENT-EXECUTION-FAILED (err u112))
(define-constant ERR-EMERGENCY-FUND-DEPLETED (err u113))

;; SYSTEM STATE VARIABLES

;; Core system controls
(define-data-var system-operational-status bool true)
(define-data-var emergency-fund-balance uint u0)

;; Auto-incrementing identifiers
(define-data-var next-available-patient-identifier uint u1)
(define-data-var next-available-provider-identifier uint u1)
(define-data-var next-available-claim-identifier uint u1)
(define-data-var next-available-payment-identifier uint u1)

;; DATA STORAGE STRUCTURES

;; Patient registry with comprehensive coverage tracking
(define-map registered-patients
    { patient-identifier: uint }
    {
        wallet-address: principal,
        full-name: (string-ascii 100),
        insurance-policy-number: (string-ascii 50),
        total-coverage-limit: uint,
        utilized-coverage-amount: uint,
        account-active-status: bool,
        registration-block-height: uint
    }
)

;; Healthcare provider registry with verification system
(define-map registered-healthcare-providers
    { provider-identifier: uint }
    {
        wallet-address: principal,
        provider-name: (string-ascii 100),
        medical-license-number: (string-ascii 50),
        medical-specialty: (string-ascii 50),
        verification-status: bool,
        account-active-status: bool,
        registration-block-height: uint
    }
)

;; Insurance company registry with coverage type definitions
(define-map registered-insurance-companies
    { company-identifier: (string-ascii 50) }
    {
        company-name: (string-ascii 100),
        company-wallet-address: principal,
        supported-coverage-types: (list 10 (string-ascii 50)),
        company-active-status: bool
    }
)

;; Comprehensive claims management system
(define-map submitted-insurance-claims
    { claim-identifier: uint }
    {
        associated-patient-id: uint,
        submitting-provider-id: uint,
        target-insurance-company: (string-ascii 50),
        medical-service-description: (string-ascii 100),
        claimed-amount: uint,
        processing-status: (string-ascii 20),
        submission-block-height: uint,
        processing-completion-block: (optional uint),
        claim-expiration-block: uint,
        final-approved-amount: (optional uint),
        claim-rejection-reason: (optional (string-ascii 200))
    }
)

;; Payment processing and transaction tracking
(define-map processed-payments
    { payment-identifier: uint }
    {
        originating-claim-id: uint,
        payer-wallet-address: principal,
        payee-wallet-address: principal,
        payment-amount: uint,
        payment-category: (string-ascii 20),
        payment-status: (string-ascii 20),
        creation-block-height: uint,
        execution-block-height: (optional uint)
    }
)

;; LOOKUP MAPPINGS & AUTHORIZATION

;; Wallet-to-ID mapping for efficient lookups
(define-map patient-wallet-lookup principal uint)
(define-map provider-wallet-lookup principal uint)

;; Administrative access control
(define-map system-administrators principal bool)

;; INPUT VALIDATION UTILITIES

(define-private (validate-string-input (input-string (string-ascii 100)))
    (and 
        (> (len input-string) u0) 
        (<= (len input-string) maximum-string-length)
    )
)

(define-private (validate-short-string-input (input-string (string-ascii 50)))
    (and 
        (> (len input-string) u0) 
        (<= (len input-string) maximum-short-string-length)
    )
)

(define-private (validate-principal-address (wallet-address principal))
    (not (is-eq wallet-address (as-contract tx-sender)))
)

(define-private (validate-positive-amount (amount uint))
    (> amount u0)
)

(define-private (validate-coverage-types-list (coverage-types (list 10 (string-ascii 50))))
    (> (len coverage-types) u0)
)

;; AUTHORIZATION & ACCESS CONTROL

(define-private (verify-system-owner-access)
    (is-eq tx-sender system-administrator)
)

(define-private (verify-administrative-access)
    (or 
        (verify-system-owner-access)
        (default-to false (map-get? system-administrators tx-sender))
    )
)

(define-private (verify-system-operational)
    (var-get system-operational-status)
)

;; ADMINISTRATIVE MANAGEMENT FUNCTIONS

(define-public (grant-administrative-privileges (new-administrator principal))
    (begin
        (asserts! (verify-system-owner-access) ERR-OWNER-ONLY)
        (asserts! (validate-principal-address new-administrator) ERR-INVALID-INPUT-DATA)
        (ok (map-set system-administrators new-administrator true))
    )
)

(define-public (revoke-administrative-privileges (administrator principal))
    (begin
        (asserts! (verify-system-owner-access) ERR-OWNER-ONLY)
        (asserts! (validate-principal-address administrator) ERR-INVALID-INPUT-DATA)
        (ok (map-delete system-administrators administrator))
    )
)

(define-public (toggle-system-operational-status)
    (begin
        (asserts! (verify-system-owner-access) ERR-OWNER-ONLY)
        (ok (var-set system-operational-status (not (var-get system-operational-status))))
    )
)

(define-public (contribute-to-emergency-fund)
    (begin
        (asserts! (verify-administrative-access) ERR-UNAUTHORIZED-ACCESS)
        (asserts! (verify-system-operational) ERR-INVALID-SYSTEM-STATE)
        (let ((contribution-amount (stx-get-balance tx-sender)))
            (asserts! (validate-positive-amount contribution-amount) ERR-INVALID-AMOUNT)
            (try! (stx-transfer? contribution-amount tx-sender (as-contract tx-sender)))
            (ok (var-set emergency-fund-balance (+ (var-get emergency-fund-balance) contribution-amount)))
        )
    )
)

;; PATIENT MANAGEMENT SYSTEM

(define-public (register-new-patient
    (patient-full-name (string-ascii 100))
    (insurance-policy-id (string-ascii 50))
    (maximum-coverage-limit uint)
)
    (begin
        (asserts! (verify-system-operational) ERR-INVALID-SYSTEM-STATE)
        (asserts! (is-none (map-get? patient-wallet-lookup tx-sender)) ERR-RESOURCE-ALREADY-EXISTS)
        (asserts! (validate-string-input patient-full-name) ERR-INVALID-INPUT-DATA)
        (asserts! (validate-short-string-input insurance-policy-id) ERR-INVALID-INPUT-DATA)
        (asserts! (validate-positive-amount maximum-coverage-limit) ERR-INVALID-AMOUNT)
        
        (let ((assigned-patient-id (var-get next-available-patient-identifier)))
            (map-set registered-patients
                { patient-identifier: assigned-patient-id }
                {
                    wallet-address: tx-sender,
                    full-name: patient-full-name,
                    insurance-policy-number: insurance-policy-id,
                    total-coverage-limit: maximum-coverage-limit,
                    utilized-coverage-amount: u0,
                    account-active-status: true,
                    registration-block-height: block-height
                }
            )
            (map-set patient-wallet-lookup tx-sender assigned-patient-id)
            (var-set next-available-patient-identifier (+ assigned-patient-id u1))
            (ok assigned-patient-id)
        )
    )
)

(define-public (update-patient-coverage-limits
    (target-patient-id uint)
    (revised-coverage-limit uint)
)
    (begin
        (asserts! (verify-administrative-access) ERR-UNAUTHORIZED-ACCESS)
        (asserts! (verify-system-operational) ERR-INVALID-SYSTEM-STATE)
        (asserts! (validate-positive-amount target-patient-id) ERR-INVALID-INPUT-DATA)
        (asserts! (validate-positive-amount revised-coverage-limit) ERR-INVALID-AMOUNT)
        
        (match (map-get? registered-patients { patient-identifier: target-patient-id })
            existing-patient-data
            (begin
                (map-set registered-patients
                    { patient-identifier: target-patient-id }
                    (merge existing-patient-data { total-coverage-limit: revised-coverage-limit })
                )
                (ok true)
            )
            ERR-RESOURCE-NOT-FOUND
        )
    )
)

;; HEALTHCARE PROVIDER MANAGEMENT

(define-public (register-healthcare-provider
    (provider-business-name (string-ascii 100))
    (medical-license-identifier (string-ascii 50))
    (provider-medical-specialty (string-ascii 50))
)
    (begin
        (asserts! (verify-system-operational) ERR-INVALID-SYSTEM-STATE)
        (asserts! (is-none (map-get? provider-wallet-lookup tx-sender)) ERR-RESOURCE-ALREADY-EXISTS)
        (asserts! (validate-string-input provider-business-name) ERR-INVALID-INPUT-DATA)
        (asserts! (validate-short-string-input medical-license-identifier) ERR-INVALID-INPUT-DATA)
        (asserts! (validate-short-string-input provider-medical-specialty) ERR-INVALID-INPUT-DATA)
        
        (let ((assigned-provider-id (var-get next-available-provider-identifier)))
            (map-set registered-healthcare-providers
                { provider-identifier: assigned-provider-id }
                {
                    wallet-address: tx-sender,
                    provider-name: provider-business-name,
                    medical-license-number: medical-license-identifier,
                    medical-specialty: provider-medical-specialty,
                    verification-status: false,
                    account-active-status: true,
                    registration-block-height: block-height
                }
            )
            (map-set provider-wallet-lookup tx-sender assigned-provider-id)
            (var-set next-available-provider-identifier (+ assigned-provider-id u1))
            (ok assigned-provider-id)
        )
    )
)

(define-public (verify-healthcare-provider-credentials (target-provider-id uint))
    (begin
        (asserts! (verify-administrative-access) ERR-UNAUTHORIZED-ACCESS)
        (asserts! (verify-system-operational) ERR-INVALID-SYSTEM-STATE)
        (asserts! (validate-positive-amount target-provider-id) ERR-INVALID-INPUT-DATA)
        
        (match (map-get? registered-healthcare-providers { provider-identifier: target-provider-id })
            existing-provider-data
            (begin
                (map-set registered-healthcare-providers
                    { provider-identifier: target-provider-id }
                    (merge existing-provider-data { verification-status: true })
                )
                (ok true)
            )
            ERR-RESOURCE-NOT-FOUND
        )
    )
)

;; INSURANCE COMPANY MANAGEMENT

(define-public (register-insurance-company
    (company-unique-identifier (string-ascii 50))
    (insurance-company-name (string-ascii 100))
    (supported-coverage-categories (list 10 (string-ascii 50)))
)
    (begin
        (asserts! (verify-administrative-access) ERR-UNAUTHORIZED-ACCESS)
        (asserts! (verify-system-operational) ERR-INVALID-SYSTEM-STATE)
        (asserts! (validate-short-string-input company-unique-identifier) ERR-INVALID-INPUT-DATA)
        (asserts! (validate-string-input insurance-company-name) ERR-INVALID-INPUT-DATA)
        (asserts! (validate-coverage-types-list supported-coverage-categories) ERR-INVALID-INPUT-DATA)
        (asserts! (is-none (map-get? registered-insurance-companies { company-identifier: company-unique-identifier })) ERR-RESOURCE-ALREADY-EXISTS)
        
        (map-set registered-insurance-companies
            { company-identifier: company-unique-identifier }
            {
                company-name: insurance-company-name,
                company-wallet-address: tx-sender,
                supported-coverage-types: supported-coverage-categories,
                company-active-status: true
            }
        )
        (ok true)
    )
)

;; CLAIMS PROCESSING SYSTEM

(define-public (submit-insurance-claim
    (target-patient-id uint)
    (submitting-provider-id uint)
    (responsible-insurance-company (string-ascii 50))
    (medical-service-performed (string-ascii 100))
    (total-service-cost uint)
)
    (begin
        (asserts! (verify-system-operational) ERR-INVALID-SYSTEM-STATE)
        (asserts! (validate-positive-amount target-patient-id) ERR-INVALID-INPUT-DATA)
        (asserts! (validate-positive-amount submitting-provider-id) ERR-INVALID-INPUT-DATA)
        (asserts! (validate-short-string-input responsible-insurance-company) ERR-INVALID-INPUT-DATA)
        (asserts! (validate-string-input medical-service-performed) ERR-INVALID-INPUT-DATA)
        (asserts! (validate-positive-amount total-service-cost) ERR-INVALID-AMOUNT)
        
        ;; Verify provider authorization and credentials
        (let ((provider-wallet-identifier (unwrap! (map-get? provider-wallet-lookup tx-sender) ERR-UNAUTHORIZED-ACCESS)))
            (asserts! (is-eq provider-wallet-identifier submitting-provider-id) ERR-UNAUTHORIZED-ACCESS)
        )
        
        ;; Verify provider verification status
        (let ((provider-credentials (unwrap! (map-get? registered-healthcare-providers { provider-identifier: submitting-provider-id }) ERR-RESOURCE-NOT-FOUND)))
            (asserts! (get verification-status provider-credentials) ERR-PROVIDER-NOT-VERIFIED)
        )
        
        ;; Verify patient exists and has sufficient coverage
        (match (map-get? registered-patients { patient-identifier: target-patient-id })
            patient-coverage-data
            (begin
                ;; Validate coverage availability
                (asserts! (>= (- (get total-coverage-limit patient-coverage-data) (get utilized-coverage-amount patient-coverage-data)) total-service-cost) ERR-COVERAGE-LIMIT-EXCEEDED)
                
                ;; Create and register new claim
                (let ((assigned-claim-id (var-get next-available-claim-identifier)))
                    (map-set submitted-insurance-claims
                        { claim-identifier: assigned-claim-id }
                        {
                            associated-patient-id: target-patient-id,
                            submitting-provider-id: submitting-provider-id,
                            target-insurance-company: responsible-insurance-company,
                            medical-service-description: medical-service-performed,
                            claimed-amount: total-service-cost,
                            processing-status: "pending",
                            submission-block-height: block-height,
                            processing-completion-block: none,
                            claim-expiration-block: (+ block-height blocks-per-day),
                            final-approved-amount: none,
                            claim-rejection-reason: none
                        }
                    )
                    (var-set next-available-claim-identifier (+ assigned-claim-id u1))
                    (ok assigned-claim-id)
                )
            )
            ERR-RESOURCE-NOT-FOUND
        )
    )
)

(define-public (process-submitted-claim
    (target-claim-id uint)
    (approval-decision bool)
    (administratively-approved-amount (optional uint))
    (detailed-rejection-reasoning (optional (string-ascii 200)))
)
    (begin
        (asserts! (verify-administrative-access) ERR-UNAUTHORIZED-ACCESS)
        (asserts! (verify-system-operational) ERR-INVALID-SYSTEM-STATE)
        (asserts! (validate-positive-amount target-claim-id) ERR-INVALID-INPUT-DATA)
        
        (match (map-get? submitted-insurance-claims { claim-identifier: target-claim-id })
            existing-claim-data
            (begin
                (asserts! (is-eq (get processing-status existing-claim-data) "pending") ERR-ALREADY-PROCESSED)
                (asserts! (<= block-height (get claim-expiration-block existing-claim-data)) ERR-CLAIM-EXPIRED)
                
                (let ((final-processing-status (if approval-decision "approved" "rejected")))
                    (map-set submitted-insurance-claims
                        { claim-identifier: target-claim-id }
                        (merge existing-claim-data {
                            processing-status: final-processing-status,
                            processing-completion-block: (some block-height),
                            final-approved-amount: administratively-approved-amount,
                            claim-rejection-reason: detailed-rejection-reasoning
                        })
                    )
                    
                    ;; Initialize payment processing if approved
                    (if approval-decision
                        (match administratively-approved-amount
                            approved-payment-amount
                            (begin
                                (try! (initiate-payment-processing target-claim-id approved-payment-amount))
                                true
                            )
                            (begin
                                (try! (initiate-payment-processing target-claim-id (get claimed-amount existing-claim-data)))
                                true
                            )
                        )
                        true
                    )
                    (ok true)
                )
            )
            ERR-RESOURCE-NOT-FOUND
        )
    )
)

;; PAYMENT PROCESSING SYSTEM

(define-private (initiate-payment-processing (originating-claim-id uint) (authorized-payment-amount uint))
    (begin
        (match (map-get? submitted-insurance-claims { claim-identifier: originating-claim-id })
            claim-payment-data
            (begin
                (let ((assigned-payment-id (var-get next-available-payment-identifier))
                      (patient-account-info (unwrap! (map-get? registered-patients { patient-identifier: (get associated-patient-id claim-payment-data) }) ERR-RESOURCE-NOT-FOUND))
                      (provider-account-info (unwrap! (map-get? registered-healthcare-providers { provider-identifier: (get submitting-provider-id claim-payment-data) }) ERR-RESOURCE-NOT-FOUND))
                      (insurance-account-info (unwrap! (map-get? registered-insurance-companies { company-identifier: (get target-insurance-company claim-payment-data) }) ERR-RESOURCE-NOT-FOUND)))
                    
                    ;; Register payment transaction
                    (map-set processed-payments
                        { payment-identifier: assigned-payment-id }
                        {
                            originating-claim-id: originating-claim-id,
                            payer-wallet-address: (get company-wallet-address insurance-account-info),
                            payee-wallet-address: (get wallet-address provider-account-info),
                            payment-amount: authorized-payment-amount,
                            payment-category: "claim-reimbursement",
                            payment-status: "pending",
                            creation-block-height: block-height,
                            execution-block-height: none
                        }
                    )
                    
                    ;; Update patient coverage utilization
                    (map-set registered-patients
                        { patient-identifier: (get associated-patient-id claim-payment-data) }
                        (merge patient-account-info { utilized-coverage-amount: (+ (get utilized-coverage-amount patient-account-info) authorized-payment-amount) })
                    )
                    
                    (var-set next-available-payment-identifier (+ assigned-payment-id u1))
                    (ok assigned-payment-id)
                )
            )
            ERR-RESOURCE-NOT-FOUND
        )
    )
)

(define-public (execute-authorized-payment (target-payment-id uint))
    (begin
        (asserts! (verify-system-operational) ERR-INVALID-SYSTEM-STATE)
        (asserts! (validate-positive-amount target-payment-id) ERR-INVALID-INPUT-DATA)
        
        (match (map-get? processed-payments { payment-identifier: target-payment-id })
            payment-execution-data
            (begin
                (asserts! (is-eq (get payment-status payment-execution-data) "pending") ERR-ALREADY-PROCESSED)
                (asserts! (is-eq tx-sender (get payer-wallet-address payment-execution-data)) ERR-UNAUTHORIZED-ACCESS)
                
                ;; Execute blockchain payment transfer
                (try! (stx-transfer? (get payment-amount payment-execution-data) tx-sender (get payee-wallet-address payment-execution-data)))
                
                ;; Update payment completion status
                (map-set processed-payments
                    { payment-identifier: target-payment-id }
                    (merge payment-execution-data {
                        payment-status: "completed",
                        execution-block-height: (some block-height)
                    })
                )
                
                (ok true)
            )
            ERR-RESOURCE-NOT-FOUND
        )
    )
)

(define-public (execute-emergency-fund-payment (target-payment-id uint))
    (begin
        (asserts! (verify-administrative-access) ERR-UNAUTHORIZED-ACCESS)
        (asserts! (verify-system-operational) ERR-INVALID-SYSTEM-STATE)
        (asserts! (validate-positive-amount target-payment-id) ERR-INVALID-INPUT-DATA)
        
        (match (map-get? processed-payments { payment-identifier: target-payment-id })
            emergency-payment-data
            (begin
                (asserts! (is-eq (get payment-status emergency-payment-data) "pending") ERR-ALREADY-PROCESSED)
                (asserts! (>= (var-get emergency-fund-balance) (get payment-amount emergency-payment-data)) ERR-EMERGENCY-FUND-DEPLETED)
                
                ;; Execute emergency fund transfer
                (try! (as-contract (stx-transfer? (get payment-amount emergency-payment-data) tx-sender (get payee-wallet-address emergency-payment-data))))
                
                ;; Update emergency fund balance
                (var-set emergency-fund-balance (- (var-get emergency-fund-balance) (get payment-amount emergency-payment-data)))
                
                ;; Update payment completion status
                (map-set processed-payments
                    { payment-identifier: target-payment-id }
                    (merge emergency-payment-data {
                        payment-status: "emergency-completed",
                        execution-block-height: (some block-height)
                    })
                )
                
                (ok true)
            )
            ERR-RESOURCE-NOT-FOUND
        )
    )
)

;; DATA RETRIEVAL FUNCTIONS

(define-read-only (get-patient-account-details (target-patient-id uint))
    (map-get? registered-patients { patient-identifier: target-patient-id })
)

(define-read-only (get-healthcare-provider-details (target-provider-id uint))
    (map-get? registered-healthcare-providers { provider-identifier: target-provider-id })
)

(define-read-only (get-insurance-claim-details (target-claim-id uint))
    (map-get? submitted-insurance-claims { claim-identifier: target-claim-id })
)

(define-read-only (get-payment-transaction-details (target-payment-id uint))
    (map-get? processed-payments { payment-identifier: target-payment-id })
)

(define-read-only (get-patient-id-from-wallet (wallet-address principal))
    (map-get? patient-wallet-lookup wallet-address)
)

(define-read-only (get-provider-id-from-wallet (wallet-address principal))
    (map-get? provider-wallet-lookup wallet-address)
)

(define-read-only (get-insurance-company-details (company-identifier (string-ascii 50)))
    (map-get? registered-insurance-companies { company-identifier: company-identifier })
)

(define-read-only (get-comprehensive-system-statistics)
    {
        system-operational: (var-get system-operational-status),
        total-registered-patients: (- (var-get next-available-patient-identifier) u1),
        total-registered-providers: (- (var-get next-available-provider-identifier) u1),
        total-submitted-claims: (- (var-get next-available-claim-identifier) u1),
        total-processed-payments: (- (var-get next-available-payment-identifier) u1),
        available-emergency-funds: (var-get emergency-fund-balance)
    }
)

;; UTILITY & CALCULATION FUNCTIONS

(define-read-only (calculate-remaining-patient-coverage (target-patient-id uint))
    (match (map-get? registered-patients { patient-identifier: target-patient-id })
        patient-coverage-info
        (some (- (get total-coverage-limit patient-coverage-info) (get utilized-coverage-amount patient-coverage-info)))
        none
    )
)

(define-read-only (check-claim-expiration-status (target-claim-id uint))
    (match (map-get? submitted-insurance-claims { claim-identifier: target-claim-id })
        claim-expiration-data
        (some (> block-height (get claim-expiration-block claim-expiration-data)))
        none
    )
)

(define-read-only (get-pending-payments-summary (wallet-address principal))
    (let ((payment-summary-placeholder (list)))
        (ok "Advanced payment querying requires additional indexing infrastructure")
    )
)