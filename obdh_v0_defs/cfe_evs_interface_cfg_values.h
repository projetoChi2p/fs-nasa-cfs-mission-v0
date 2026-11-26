/**
 * @file
 *
 * obdh_v0 mission override of cFE's default_cfe_evs_interface_cfg_values.h
 * (mission/interface settings of the EVS module).
 *
 * Replaces the corresponding values from the old single-file
 * obdh_v0_mission_cfg.h (pre-Draco layout).
 *
 * Every setting listed in cfe/modules/evs/fsw/inc/cfe_evs_interface_cfg.h must be mapped here,
 * because CFE_MISSION_EVS_CFGVAL(x) pastes the setting name onto the prefix below.
 * Settings this mission did not change map to cFE's DEFAULT_ value.
 */
#ifndef OBDH_V0_CFE_EVS_INTERFACE_CFG_VALUES_H
#define OBDH_V0_CFE_EVS_INTERFACE_CFG_VALUES_H

#define CFE_MISSION_EVS_CFGVAL(x) OBDH_V0_CFE_MISSION_EVS_##x

/* ---- Values changed for obdh_v0 ---- */
#define OBDH_V0_CFE_MISSION_EVS_MAX_MESSAGE_LENGTH  150 /* cFE default: 122 */

/* ---- Unchanged: cFE defaults ---- */

#endif /* OBDH_V0_CFE_EVS_INTERFACE_CFG_VALUES_H */
