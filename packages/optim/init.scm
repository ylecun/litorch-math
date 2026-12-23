;; ============================================================================
;; packages/optim/init.scm — Numerical & Scientific Optimization Suite
;; ============================================================================
;;
;; Load globally:       (import "optim")
;; Load namespaced:     (import "optim" as 'opt)

(define __doc__ "Numerical & scientific optimization library for LiTorch: Strong-Wolfe line search, Nonlinear & Linear Conjugate Gradient (PR+, FR, HS, DY, HZ), BFGS, L-BFGS, Hessian-Free Newton-CG, Barzilai-Borwein, Gradient Descent, Nelder-Mead, and functional `minimize`.")

(load "optim.scm")
