;; examples/applied-math/prob_demo.scm — Differentiable Probabilistic Programming Demo (`packages/prob`)
;;
;; Demonstrates Pyro/Gen-style Bayesian modeling and inference on PyTorch autograd:
;;   1. Bayesian Linear Regression (`y = w*x + b + eps`) with MAP, SVI, and HMC
;;      posterior uncertainty quantification & predictive credible intervals
;;   2. Robust Regression under outliers (comparing Normal vs. Laplace likelihoods)
;;   3. Bayesian Model Comparison (Linear vs. Quadratic) via Importance Sampling log-evidence
;;
;; Usage (after `./lipip install prob`):
;;   ./litorch local/examples/prob/prob_demo.scm
;; Or directly from a sibling checkout of `litorch-math`:
;;   LITORCH_PACKAGE_PATH=../litorch-math/packages ./litorch ../litorch-math/examples/applied-math/prob_demo.scm

(import "prob")

(torch-manual-seed! 42)

(define (fmt3 x) (/ (round (* x 1000.0)) 1000.0))

(define (mean-std xs)
  (let* ((n (exact->inexact (length xs)))
         (m (/ (fold-left + 0.0 xs) n))
         (v (/ (fold-left (lambda (acc x) (+ acc (* (- x m) (- x m)))) 0.0 xs) n)))
    (list m (sqrt v))))

(println "==================================================================")
(println "  LiTorch Differentiable Probabilistic Programming (`packages/prob`)")
(println "==================================================================\n")

;; ============================================================================
;; 1. Bayesian Linear Regression: y = w * x + b + Normal(0, sigma)
;; ============================================================================
(println "--- 1. Bayesian Linear Regression (MAP vs. SVI vs. HMC) ---")

(define true-w 2.5)
(define true-b -1.0)
(define true-sigma 0.6)

(define x-data (tensor-linspace -2.0 2.0 24))
(define y-data (+ (* true-w x-data) true-b (* true-sigma (tensor-randn '(24)))))

;; Generative model: priors on slope `w`, intercept `b`, and log noise `log-sigma`
(define (linreg-model)
  (let* ((w         (sample 'w         (Normal 0.0 5.0)))
         (b         (sample 'b         (Normal 0.0 5.0)))
         (log-sigma (sample 'log-sigma (Normal 0.0 1.0)))
         (sigma     (exp log-sigma))
         (mu        (+ (* w x-data) b)))
    (observe 'y (Normal mu sigma) y-data)
    (list w b sigma)))

;; Initial latent values for MAP and HMC
(define init-latents (make-dict))
(dict-set! init-latents 'w         (tensor 0.0))
(dict-set! init-latents 'b         (tensor 0.0))
(dict-set! init-latents 'log-sigma (tensor 0.0))

;; (a) Maximum A Posteriori (MAP)
(define map-res (map-estimate linreg-model init-latents 400 0.05))
(println (format "  Ground truth : w = ~a,  b = ~a,  sigma = ~a"
                 true-w true-b true-sigma))
(println (format "  MAP estimate : w = ~a,  b = ~a,  sigma = ~a"
                 (fmt3 ((dict-ref map-res 'w) 'item))
                 (fmt3 ((dict-ref map-res 'b) 'item))
                 (fmt3 (exp ((dict-ref map-res 'log-sigma) 'item)))))

;; (b) Stochastic Variational Inference (SVI) — mean-field Gaussian guide q(w, b, log-sigma)
(define (linreg-guide)
  (let ((w-loc  (param 'w-loc  0.0)) (w-ls  (param 'w-ls  -0.5))
        (b-loc  (param 'b-loc  0.0)) (b-ls  (param 'b-ls  -0.5))
        (s-loc  (param 's-loc  0.0)) (s-ls  (param 's-ls  -0.5)))
    (sample 'w         (Normal w-loc (exp w-ls)))
    (sample 'b         (Normal b-loc (exp b-ls)))
    (sample 'log-sigma (Normal s-loc (exp s-ls)))))

(define svi (SVI linreg-model linreg-guide 0.04))
(svi.fit! 500 4)
(define qp (svi.params))
(println (format "  SVI posterior: w = ~a +/- ~a,  b = ~a +/- ~a,  sigma ~= ~a"
                 (fmt3 ((dict-ref qp 'w-loc) 'item))
                 (fmt3 (exp ((dict-ref qp 'w-ls) 'item)))
                 (fmt3 ((dict-ref qp 'b-loc) 'item))
                 (fmt3 (exp ((dict-ref qp 'b-ls) 'item)))
                 (fmt3 (exp ((dict-ref qp 's-loc) 'item)))))

;; (c) Hamiltonian Monte Carlo (HMC) — exact autograd leapfrog + Metropolis-Hastings
(define hmc (hmc-sample linreg-model map-res 300 100 0.04 8))
(define hs  (dict-ref hmc 'samples))
(define w-ms (mean-std (map (lambda (d) ((dict-ref d 'w) 'item)) hs)))
(define b-ms (mean-std (map (lambda (d) ((dict-ref d 'b) 'item)) hs)))
(define s-ms (mean-std (map (lambda (d) (exp ((dict-ref d 'log-sigma) 'item))) hs)))

(println (format "  HMC posterior: w = ~a +/- ~a,  b = ~a +/- ~a,  sigma = ~a +/- ~a  (accept=~a%)"
                 (fmt3 (car w-ms)) (fmt3 (cadr w-ms))
                 (fmt3 (car b-ms)) (fmt3 (cadr b-ms))
                 (fmt3 (car s-ms)) (fmt3 (cadr s-ms))
                 (fmt3 (* 100.0 (dict-ref hmc 'accept-rate)))))

;; Posterior predictive distribution at an unseen test point x_new = 4.0
(define x-new 4.0)
(define pred-samples
  (map (lambda (d) (+ (* ((dict-ref d 'w) 'item) x-new) ((dict-ref d 'b) 'item))) hs))
(define pred-ms (mean-std pred-samples))
(println (format "  Posterior predictive E[y | x=~a] = ~a +/- ~a  (true mean = ~a)\n"
                 x-new (fmt3 (car pred-ms)) (fmt3 (cadr pred-ms))
                 (fmt3 (+ (* true-w x-new) true-b))))

;; ============================================================================
;; 2. Robust Bayesian Regression Under Outliers (Normal vs. Laplace)
;; ============================================================================
(println "--- 2. Robust Regression with Outliers (Normal vs. Laplace) ---")

;; Contaminate the last two points with huge positive outliers (+18.0)
(define outliers (tensor-cat (list (tensor-zeros '(22)) (tensor '(18.0 18.0))) 0))
(define y-noisy (+ y-data outliers))

(define (gaussian-outlier-model)
  (let ((w (sample 'w (Normal 0.0 5.0)))
        (b (sample 'b (Normal 0.0 5.0))))
    (observe 'y (Normal (+ (* w x-data) b) 0.6) y-noisy)))

(define (laplace-outlier-model)
  (let ((w (sample 'w (Normal 0.0 5.0)))
        (b (sample 'b (Normal 0.0 5.0))))
    (observe 'y (Laplace (+ (* w x-data) b) 0.6) y-noisy)))

(define wb-init (make-dict))
(dict-set! wb-init 'w (tensor 0.0))
(dict-set! wb-init 'b (tensor 0.0))

(define res-gauss (map-estimate gaussian-outlier-model wb-init 400 0.05))
(define res-lap   (map-estimate laplace-outlier-model  wb-init 400 0.05))

(println (format "  True slope/intercept   : w = ~a,  b = ~a" true-w true-b))
(println (format "  Gaussian likelihood    : w = ~a,  b = ~a  (pulled by outliers)"
                 (fmt3 ((dict-ref res-gauss 'w) 'item))
                 (fmt3 ((dict-ref res-gauss 'b) 'item))))
(println (format "  Laplace likelihood     : w = ~a,  b = ~a  (robust!)\n"
                 (fmt3 ((dict-ref res-lap 'w) 'item))
                 (fmt3 ((dict-ref res-lap 'b) 'item))))

;; ============================================================================
;; 3. Bayesian Model Comparison via Importance Sampling Log-Evidence (log Z)
;; ============================================================================
(println "--- 3. Bayesian Model Comparison (Linear vs. Quadratic via log Z) ---")

;; Data generated from a quadratic curve: y = 0.8*x^2 - 0.5*x + 0.3 + noise
(define xm (tensor-linspace -2.0 2.0 16))
(define ym (+ (* 0.8 xm xm) (* -0.5 xm) 0.3 (* 0.35 (tensor-randn '(16)))))

(define (model-linear)
  (let ((w1 (sample 'w1 (Normal 0.0 2.0)))
        (b  (sample 'b  (Normal 0.0 2.0))))
    (observe 'y (Normal (+ (* w1 xm) b) 0.4) ym)))

(define (model-quadratic)
  (let ((w2 (sample 'w2 (Normal 0.0 2.0)))
        (w1 (sample 'w1 (Normal 0.0 2.0)))
        (b  (sample 'b  (Normal 0.0 2.0))))
    (observe 'y (Normal (+ (* w2 xm xm) (* w1 xm) b) 0.4) ym)))

(define is-lin  (importance-sample model-linear    800))
(define is-quad (importance-sample model-quadratic 800))
(define lz-lin  (dict-ref is-lin  'log-z))
(define lz-quad (dict-ref is-quad 'log-z))

(println (format "  log p(D | Linear)    = ~a" (fmt3 lz-lin)))
(println (format "  log p(D | Quadratic) = ~a" (fmt3 lz-quad)))
(println (format "  Log Bayes Factor (Quad / Lin) = ~a  (> 0 favors Quadratic!)"
                 (fmt3 (- lz-quad lz-lin))))
