# PSP customization for the mpfs-discovery-freertos toolchain (Draco PSP: applied to psp/pspconfig.h.in).
# Like ..._osconfig.cmake, it can be named after default, a cpu name or a toolchain name.

# Total size of the statically allocated PSP reserved memory block (boot record,
# exception storage, reset area, CDS, user reserved, RAM disk), used by
# psp/fsw/shared-freertos/src/cfe_psp_memory.c.
# Must be >= the sum of the cFE sizes in cfe_es_internal_cfg_values.h
# (CDS_SIZE, USER_RESERVED_SIZE, RAM_DISK_SECTOR_SIZE * RAM_DISK_NUM_SECTORS) plus the reset area.
# Previously CFE_PSP_RESERVED_MEMORY_SIZE in cpu1_platform_cfg.h.
set(PSP_CONFIG_RESERVED_MEMORY_SIZE 61440) # 60 KiB (60 KiB for MFS RAMDISK, 110 KiB for FAT RAMDISK)
