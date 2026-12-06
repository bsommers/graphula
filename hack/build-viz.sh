#!/bin/sh
set -eu

ROOT="$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)"
cd "$ROOT"

echo "==> [viz] 1. build release wasm32 binary (graphula-ffi)"
cargo build --release -p graphula-ffi --target wasm32-unknown-unknown

echo "==> [viz] 2. build release CLI (graphula-cli)"
cargo build --release -p graphula-cli

mkdir -p viz/assets/fixtures viz/exports
cp target/wasm32-unknown-unknown/release/graphula_ffi.wasm viz/assets/graphula_ffi.wasm
cp fixtures/*.json fixtures/*.jsonl viz/assets/fixtures/

CLI="./target/release/graphula"

echo "==> [viz] 3. export standalone zero-CDN 3D HTML scenes"
"$CLI" export-html fixtures/us-tax-2024.json \
  --axis-x salary --min-x 0 --max-x 250000 \
  --axis-y pretax_401k --min-y 0 --max-y 23000 \
  -c filing_status=single -c qualifying_children=0 \
  --output total_tax --output net_cash --output savers_credit_cliff \
  --maximize net_cash \
  --3d --z-output total_tax \
  --out viz/exports/tax-cliff-3d.html

"$CLI" tune2d fixtures/brand-impersonation.json \
  --input fixtures/brand-impersonation-labeled.jsonl \
  --param-x impersonation_threshold --param-y visual_weight \
  --output verdict --positive impersonation \
  --html-3d viz/exports/tune2d-plateau-3d.html \
  --json >/dev/null

"$CLI" export-html fixtures/derived-categorization.json \
  --axis-x anomaly_score --min-x 0 --max-x 100 \
  --axis-y trust_score --min-y 0 --max-y 100 \
  --output composite_risk --output verdict \
  --flip-at-x 75 --flip-at-y 20 --weight-x 2 --weight-y 1 --step 1 \
  --target "verdict==allow" \
  --3d --z-output composite_risk \
  --out viz/exports/categorization-flip-3d.html

"$CLI" export-html fixtures/saas-tiered-pricing.json \
  --axis-x api_calls_k --min-x 0 --max-x 5000 \
  --axis-y seats --min-y 1 --max-y 500 \
  -c region=us -c billing_cycle=monthly -c contract_tier=auto \
  -p storage_gb=500 \
  --output effective_monthly_cost --output recommended_plan --output growth_seat_credit --output billing_flags \
  --3d --z-output effective_monthly_cost \
  --out viz/exports/saas-pricing-3d.html

"$CLI" export-html fixtures/enclave-accelerator-budget.json \
  --axis-x inner_dim_k --min-x 1 --max-x 64 \
  --axis-y cycle_budget --min-y 100 --max-y 4000 \
  -c tile_shape=8x8 -c capability_level=io_bounded -c target_fabric=compact_fpga \
  -p sram_pages=4 -p output_bytes=256 \
  --output cycle_headroom --output tile_cycle_cost --output ratification_verdict --output enclave_tags \
  --3d --z-output cycle_headroom \
  --out viz/exports/enclave-budget-3d.html

"$CLI" export-html fixtures/relu-2d-safety.json \
  --axis-x x1 --min-x -10 --max-x 10 \
  --axis-y x2 --min-y -10 --max-y 10 \
  -c shield_mode=active -p safety_margin=0 \
  --output unsafe_logit --output verdict --output active_neurons \
  --flip-at-x 8 --flip-at-y 0 --weight-x 1 --weight-y 1 --step 1/2 \
  --target "verdict==safe" \
  --3d --z-output unsafe_logit \
  --out viz/exports/relu-safety-3d.html

"$CLI" export-html fixtures/tropical-grobner-fan.json \
  --axis-x wx --min-x -6 --max-x 6 \
  --axis-y wy --min-y -6 --max-y 6 \
  -p c_shift=0 \
  --output trop_val --output initial_monomial \
  --3d --z-output trop_val \
  --out viz/exports/tropical-grobner-3d.html

echo "==> [viz] READY: serve repo root (e.g. python3 -m http.server -d viz 8080)"
ls -lh viz/assets/graphula_ffi.wasm viz/exports/*.html
