;; title: GrantSystem
;; version: 1.0.0
;; summary: Research or development grants with oversight committee approval
;; description: A comprehensive grant management system that allows researchers/developers to propose grants,
;;              oversight committee members to vote on proposals, and manages fund distribution with milestone tracking.

;; traits
;;

;; token definitions
;;

;; constants
;;
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-committee-member (err u101))
(define-constant err-grant-not-found (err u102))
(define-constant err-already-voted (err u103))
(define-constant err-grant-not-approved (err u104))
(define-constant err-grant-already-approved (err u105))
(define-constant err-insufficient-funds (err u106))
(define-constant err-invalid-milestone (err u107))
(define-constant err-milestone-not-completed (err u108))
(define-constant err-unauthorized (err u109))
(define-constant err-grant-expired (err u110))
(define-constant err-invalid-amount (err u111))
(define-constant err-already-committee-member (err u112))

;; Minimum votes required for grant approval
(define-constant min-approval-votes u3)

;; data vars
;;
(define-data-var grant-id-nonce uint u0)
(define-data-var committee-member-count uint u0)

;; data maps
;;

;; Committee members
(define-map committee-members principal bool)

;; Grant proposals
(define-map grants
    uint
    {
        proposer: principal,
        title: (string-ascii 100),
        description: (string-ascii 500),
        amount: uint,
        duration-blocks: uint,
        created-at: uint,
        approved: bool,
        rejected: bool,
        votes-for: uint,
        votes-against: uint,
        funds-distributed: uint,
        completed: bool
    }
)

;; Committee votes on grants
(define-map grant-votes
    {grant-id: uint, voter: principal}
    {vote: bool, voted-at: uint}
)

;; Milestones for each grant
(define-map grant-milestones
    {grant-id: uint, milestone-id: uint}
    {
        description: (string-ascii 200),
        amount: uint,
        completed: bool,
        completed-at: (optional uint),
        approved-by: (optional principal)
    }
)

;; Track who voted on each grant
(define-map grant-voters
    {grant-id: uint, voter: principal}
    bool
)

;; public functions
;;

;; Initialize contract with initial committee members
(define-public (add-committee-member (member principal))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (asserts! (is-none (map-get? committee-members member)) err-already-committee-member)
        (map-set committee-members member true)
        (var-set committee-member-count (+ (var-get committee-member-count) u1))
        (ok true)
    )
)

;; Remove committee member
(define-public (remove-committee-member (member principal))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (asserts! (is-some (map-get? committee-members member)) err-not-committee-member)
        (map-delete committee-members member)
        (var-set committee-member-count (- (var-get committee-member-count) u1))
        (ok true)
    )
)

;; Submit a grant proposal
(define-public (submit-grant-proposal
    (title (string-ascii 100))
    (description (string-ascii 500))
    (amount uint)
    (duration-blocks uint))
    (let
        (
            (grant-id (var-get grant-id-nonce))
        )
        (asserts! (> amount u0) err-invalid-amount)
        (map-set grants grant-id {
            proposer: tx-sender,
            title: title,
            description: description,
            amount: amount,
            duration-blocks: duration-blocks,
            created-at: stacks-block-height,
            approved: false,
            rejected: false,
            votes-for: u0,
            votes-against: u0,
            funds-distributed: u0,
            completed: false
        })
        (var-set grant-id-nonce (+ grant-id u1))
        (ok grant-id)
    )
)

;; Committee member votes on a grant proposal
(define-public (vote-on-grant (grant-id uint) (vote-for bool))
    (let
        (
            (grant (unwrap! (map-get? grants grant-id) err-grant-not-found))
            (voter tx-sender)
        )
        (asserts! (is-committee-member voter) err-not-committee-member)
        (asserts! (is-none (map-get? grant-voters {grant-id: grant-id, voter: voter})) err-already-voted)
        (asserts! (not (get approved grant)) err-grant-already-approved)
        (asserts! (not (get rejected grant)) err-grant-already-approved)

        ;; Record the vote
        (map-set grant-votes {grant-id: grant-id, voter: voter} {vote: vote-for, voted-at: stacks-block-height})
        (map-set grant-voters {grant-id: grant-id, voter: voter} true)

        ;; Update vote counts
        (if vote-for
            (map-set grants grant-id (merge grant {votes-for: (+ (get votes-for grant) u1)}))
            (map-set grants grant-id (merge grant {votes-against: (+ (get votes-against grant) u1)}))
        )

        ;; Check if grant should be approved or rejected
        (let ((updated-grant (unwrap! (map-get? grants grant-id) err-grant-not-found)))
            (if (>= (get votes-for updated-grant) min-approval-votes)
                (map-set grants grant-id (merge updated-grant {approved: true}))
                (if (>= (get votes-against updated-grant) min-approval-votes)
                    (map-set grants grant-id (merge updated-grant {rejected: true}))
                    true
                )
            )
        )

        (ok true)
    )
)

;; Add milestone to approved grant
(define-public (add-milestone
    (grant-id uint)
    (milestone-id uint)
    (description (string-ascii 200))
    (amount uint))
    (let
        (
            (grant (unwrap! (map-get? grants grant-id) err-grant-not-found))
        )
        (asserts! (is-eq tx-sender (get proposer grant)) err-unauthorized)
        (asserts! (get approved grant) err-grant-not-approved)
        (asserts! (> amount u0) err-invalid-amount)

        (map-set grant-milestones
            {grant-id: grant-id, milestone-id: milestone-id}
            {
                description: description,
                amount: amount,
                completed: false,
                completed-at: none,
                approved-by: none
            }
        )
        (ok true)
    )
)

;; Mark milestone as completed (by grant proposer)
(define-public (complete-milestone (grant-id uint) (milestone-id uint))
    (let
        (
            (grant (unwrap! (map-get? grants grant-id) err-grant-not-found))
            (milestone (unwrap! (map-get? grant-milestones {grant-id: grant-id, milestone-id: milestone-id}) err-invalid-milestone))
        )
        (asserts! (is-eq tx-sender (get proposer grant)) err-unauthorized)
        (asserts! (not (get completed milestone)) err-milestone-not-completed)

        (map-set grant-milestones
            {grant-id: grant-id, milestone-id: milestone-id}
            (merge milestone {
                completed: true,
                completed-at: (some stacks-block-height)
            })
        )
        (ok true)
    )
)

;; Approve milestone completion and release funds (by committee member)
(define-public (approve-milestone-and-release-funds (grant-id uint) (milestone-id uint))
    (let
        (
            (grant (unwrap! (map-get? grants grant-id) err-grant-not-found))
            (milestone (unwrap! (map-get? grant-milestones {grant-id: grant-id, milestone-id: milestone-id}) err-invalid-milestone))
            (milestone-amount (get amount milestone))
        )
        (asserts! (is-committee-member tx-sender) err-not-committee-member)
        (asserts! (get approved grant) err-grant-not-approved)
        (asserts! (get completed milestone) err-milestone-not-completed)
        (asserts! (<= (+ (get funds-distributed grant) milestone-amount) (get amount grant)) err-insufficient-funds)

        ;; Transfer funds to proposer
        (try! (stx-transfer? milestone-amount (as-contract tx-sender) (get proposer grant)))

        ;; Update milestone
        (map-set grant-milestones
            {grant-id: grant-id, milestone-id: milestone-id}
            (merge milestone {approved-by: (some tx-sender)})
        )

        ;; Update grant funds distributed
        (map-set grants grant-id
            (merge grant {
                funds-distributed: (+ (get funds-distributed grant) milestone-amount)
            })
        )

        (ok true)
    )
)

;; Fund the contract (anyone can add STX to the grant pool)
(define-public (fund-contract (amount uint))
    (begin
        (asserts! (> amount u0) err-invalid-amount)
        (try! (stx-transfer? amount tx-sender (as-contract tx-sender)))
        (ok true)
    )
)

;; Mark grant as completed
(define-public (mark-grant-completed (grant-id uint))
    (let
        (
            (grant (unwrap! (map-get? grants grant-id) err-grant-not-found))
        )
        (asserts! (is-committee-member tx-sender) err-not-committee-member)
        (asserts! (get approved grant) err-grant-not-approved)

        (map-set grants grant-id (merge grant {completed: true}))
        (ok true)
    )
)

;; read only functions
;;

;; Check if principal is committee member
(define-read-only (is-committee-member (member principal))
    (default-to false (map-get? committee-members member))
)

;; Get grant details
(define-read-only (get-grant (grant-id uint))
    (map-get? grants grant-id)
)

;; Get milestone details
(define-read-only (get-milestone (grant-id uint) (milestone-id uint))
    (map-get? grant-milestones {grant-id: grant-id, milestone-id: milestone-id})
)

;; Get vote details
(define-read-only (get-vote (grant-id uint) (voter principal))
    (map-get? grant-votes {grant-id: grant-id, voter: voter})
)

;; Check if voter has voted on grant
(define-read-only (has-voted (grant-id uint) (voter principal))
    (default-to false (map-get? grant-voters {grant-id: grant-id, voter: voter}))
)

;; Get current grant ID nonce
(define-read-only (get-grant-id-nonce)
    (ok (var-get grant-id-nonce))
)

;; Get committee member count
(define-read-only (get-committee-member-count)
    (ok (var-get committee-member-count))
)

;; Get contract balance
(define-read-only (get-contract-balance)
    (ok (stx-get-balance (as-contract tx-sender)))
)

;; Get contract owner
(define-read-only (get-contract-owner)
    (ok contract-owner)
)

;; private functions
;;
