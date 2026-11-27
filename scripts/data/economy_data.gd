## EconomyData: every tunable number for Bone income, costs and growth.
## Logic lives in run/economy.gd; this file holds data only (GDD §12.3).
## M1 only reads ENEMY_GROWTH (through Economy.enemy_scale()); the rest is the
## §12.3 table for the M2 / M3 shop and economy agents.
class_name EconomyData
extends RefCounted

## Bone paid for winning wave 1, before any multiplier. Units: Bone. Range 1-20.
const BONE_BASE: float = 4.0  # TUNING (not in GDD)

## Per-wave growth of Bone income (B(w) = BONE_BASE * BONE_GROWTH^(w-1)).
## Unitless multiplier. Range 1.01-1.15; must stay below ENEMY_GROWTH for runs to wall.
const BONE_GROWTH: float = 1.08  # TUNING (not in GDD)

## Per-wave growth of enemy HP and damage (E(w) = E0 * ENEMY_GROWTH^(w-1)).
## Unitless multiplier. Range 1.03-1.12.
const ENEMY_GROWTH: float = 1.07  # TUNING (not in GDD)

## Cost growth for each class level (C(l) = tier cost * LEVEL_COST_GROWTH^l).
## Unitless multiplier. Range 1.05-1.30.
const LEVEL_COST_GROWTH: float = 1.15  # TUNING (not in GDD)

## Stat multiplier gained per class level, compounding. Unitless. Range 1.02-1.15.
const LEVEL_STAT_GAIN: float = 1.08  # TUNING (not in GDD)

## Shop price multiplier applied once per act after Act I. Unitless. Range 1.0-2.0.
const ACT_PRICE_SCALE: float = 1.35  # TUNING (not in GDD)

## Longest stretch of offline time that pays out, before Fortune upgrades.
## Units: seconds. Range 3600-86400.
const OFFLINE_CAP_S: int = 43200  # TUNING (not in GDD) DECISIONS D3 (12 h kept)

## Bone of a stage boss's first clear in a descent, as a multiple of B(w)
## (replaces the normal pay, not added to it). Range 1-50.
const BOSS_FIRST_CLEAR_MULT: float = 10.0  # GDD §6.2
## Waves per stage (wave 10, 20, ... is a boss). Range fixed.
const WAVES_PER_STAGE: int = 10  # GDD §2.2
## Waves per act (three stages). Range fixed.
const WAVES_PER_ACT: int = 30  # GDD §2.2
## Bone multiplier M_bone of B(w) before Soul Ash upgrades (Grave Tithe, M3). Range 0.1-100.
const BONE_MULT: float = 1.0  # GDD §6.1
## Enemy tables (EnemyData.ACTS ids) in campaign order, one per act. A wave
## past the last built act keeps fighting the last table (growth continues;
## DECISIONS R1). Replaced by the Campaign helper when the acts exist.
const ACT_TABLES: Array[String] = ["covenant"]  # TUNING (not in GDD)
## Fraction of B(w) a LOST fight pays while the descent has not won any wave
## yet (no soft lock at wave 1; 0 once a wave is won, as GDD §6.2). Range 0-1.
const FIRST_WIN_MERCY: float = 1.0  # TUNING (not in GDD) DECISIONS R8
