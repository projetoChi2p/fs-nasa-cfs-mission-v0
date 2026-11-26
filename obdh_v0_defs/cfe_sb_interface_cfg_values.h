/**
 * @file
 *
 * obdh_v0 mission override of cFE's default_cfe_sb_interface_cfg_values.h
 * (mission/interface settings of the SB module).
 *
 * Replaces the corresponding values from the old single-file
 * obdh_v0_mission_cfg.h (pre-Draco layout).
 *
 * Every setting listed in cfe/modules/sb/fsw/inc/cfe_sb_interface_cfg.h must be mapped here,
 * because CFE_MISSION_SB_CFGVAL(x) pastes the setting name onto the prefix below.
 * Settings this mission did not change map to cFE's DEFAULT_ value.
 */
#ifndef OBDH_V0_CFE_SB_INTERFACE_CFG_VALUES_H
#define OBDH_V0_CFE_SB_INTERFACE_CFG_VALUES_H

#define CFE_MISSION_SB_CFGVAL(x) OBDH_V0_CFE_MISSION_SB_##x

/* ---- Values changed for obdh_v0 ---- */
#define OBDH_V0_CFE_MISSION_SB_MAX_SB_MSG_SIZE      512 /* cFE default: 32768 */
#define OBDH_V0_CFE_MISSION_SB_MAX_PIPES            64 /* cFE default: 32 */

/* ---- Unchanged: cFE defaults ---- */
#define OBDH_V0_CFE_MISSION_SB_SUB_ENTRIES_PER_PKT  DEFAULT_CFE_MISSION_SB_SUB_ENTRIES_PER_PKT

#endif /* OBDH_V0_CFE_SB_INTERFACE_CFG_VALUES_H */
