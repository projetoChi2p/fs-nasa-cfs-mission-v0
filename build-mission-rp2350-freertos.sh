#!/bin/bash

# script 2>&1 | tee output.txt

# Make file variables:

MAKEFILE=Makefile
MISSIONCONFIG="obdh_v0"

JOBS=""
# JOBS="-j 10"
SIMULATION="rp2350-riscv-freertos"

# Set Make verbose
export VERBOSE=1
# 2026-01-10 FBV FreeRTOS, while handling exception, make assumptions about
#                instruction size. It may or may not be safe.
#                Just in case, we can avoid the C extension.
export RISCV_MARCH="rv32ima_zicsr_zifencei_zba_zbb_zbs_zbkb_zca_zcb_zcmp"
export RISCV_MABI="ilp32"
export RISCV_GCC_PATH=/opt/riscv-gnu-toolchain-15.1.0-2025.12.27-rp2350

# ``SIMULATION``: If set, this will override the architecture(s) specified
# in the targets file.

OUTDIR=build_${MISSIONCONFIG}_${SIMULATION} # defaults to 'build'

# Where the successful build copies core-cpu1.elf to (created if needed).
# Default: the top of the build folder. Change it to e.g. ${HOME}/Downloads if you
# flash from another folder.
ELF_COPY_DIR=${ROOT_DIR:-$(dirname $(realpath ${BASH_SOURCE[0]}))}/${OUTDIR}

#DESTDIR defaults to ${OUTDIR}
#INSTALLPREFIX defaults to ${DESTDIR}/exe
#BUILDTYPE defaults to "debug"
#ARCH defaults to 'native/default_cpu1'

# CMake valid build types are: Debug, Release, RelWithDebInfo and MinSizeRel
# See ...defs/toolchain-${SIMULATION}.cmake for occasional overrides on CMAKE_FLAGS_*
# BUILDTYPE=Debug
BUILDTYPE=Release

export ENABLE_UNIT_TESTS=0

CLEANREBUILD=0

if [ $# -gt 1 ]; then
    echo "Use: $0 [clean]"
    exit -1
elif [ $# -eq 1 ]; then
    if [ "$1" == "clean" ]; then
        CLEANREBUILD=1
    else
        echo "Use: $0 [clean]"
        exit -1
    fi
fi

export HOSTNAME=$(hostname -f)
export USER=$(whoami)

#GCC_ROOT=/media/fabiob/portdev/toolchain_pc/gcc-12.2.0-multilib
#LD_LIBRARY_PATH=${GCC_PATH}/
#PATH=${GCC_ROOT}/bin:$PATH

THIS_SCRIPT=${BASH_SOURCE[0]}
THIS_SCRIPT_FULLNAME=$(realpath $THIS_SCRIPT)
THIS_SCRIPT=$(basename ${THIS_SCRIPT_FULLNAME})
ROOT_DIR=$(dirname $THIS_SCRIPT_FULLNAME)

if [ "${BASH_SOURCE[0]}" == "${0}" ]; then
    echo "${THIS_SCRIPT}:RUNNING $THIS_SCRIPT_FULLNAME"
    THIS_BASH_SCRIPT_SOURCED=0
else
    echo "${THIS_SCRIPT}:SOURCING $THIS_SCRIPT_FULLNAME"
    THIS_BASH_SCRIPT_SOURCED=1
fi


#!/bin/bash

# Make file variables:

# cFS build considers a multi-target/board/cpu complex system
# including one node with is the 'host' unit of the 'native' kind
# to which tools are built.
# for any other nodes, of different kind determined by the toolchain
# name, e.g. 'arm-cortexa8_neon-linux-gnueabi', a different set of
# cFS modules and apps can be built and deployed to be integrated
# over the bus network
# These node can be homogeneous or heretogeneous cores on a single or
# on different SoCs.

# Make/CMake build will iterate over host and all other target CPUs
# build its respective software components.

# For this specific build, we will have a single CPU which is the
# 'native' host x64 computer running Linux.

# cFE top CMake variables
#${TARGETSYSTEM} represents the system type, matching the toolchain.
#MISSION_SOURCE_DIR defaults to cFE parent dir, e.g. cFS repo root dir
#MISSIONCONFIG may be autodetected
# CMake cFE will scan $MISSION_SOURCE_DIR for any path ending with _defs and, if found, will extract mission name from path
# For instance, given cFS repo top path .../nasa-cfs-2023-08-22-dev/obdh_v0_defs MISSIONCONFIG becomes 'obdh_v0'
#Then
#... MISSION_DEFS <= ${MISSION_SOURCE_DIR}/${MISSIONCONFIG}_defs
#MISSION_DEFS can be populated from .../cfe/cmake/sample_defs

# ${MISSION_DEFS}/targets.cmake                            ---> (mandatory)
# ${MISSION_DEFS}/global_build_options.cmake               ---> (OPTIONAL)  global-scope build customization
# ${MISSION_DEFS}/arch_build_custom.cmake                  ---> (OPTIONAL)  all cpus/nodes common customization
# ${MISSION_DEFS}/arch_build_custom_${TARGETSYSTEM}.cmake  ---> (OPTIONAL)  ${TARGETSYSTEM} cpus/nodes specific customization
# ${MISSION_DEFS}/mission_build_custom.cmake               ---> (OPTIONAL)  host/native??? customization

THIS_SCRIPT=${BASH_SOURCE[0]}
THIS_SCRIPT_FULLNAME=$(realpath $THIS_SCRIPT)
THIS_SCRIPT=$(basename ${THIS_SCRIPT_FULLNAME})
ROOT_DIR=$(dirname $THIS_SCRIPT_FULLNAME)
cp cfe/cmake/Makefile.sample Makefile

#(return 0 2>/dev/null) && THIS_BASH_SCRIPT_SOURCED=1 || THIS_BASH_SCRIPT_SOURCED=0

if [ "${BASH_SOURCE[0]}" == "${0}" ]; then
    THIS_BASH_SCRIPT_SOURCED=0
else
    THIS_BASH_SCRIPT_SOURCED=1
fi

echo "${THIS_SCRIPT}:RUNNING $THIS_SCRIPT_FULLNAME"

cd ${ROOT_DIR}

if [ ! -d ${ROOT_DIR}/${OUTDIR} ]; then
    CLEANREBUILD=1
fi

if [ $CLEANREBUILD == 1 ]; then
    #mkdir -p ${ROOT_DIR}/${OUTDIR}
    #cd ${ROOT_DIR}/${OUTDIR}
    rm -rf ${ROOT_DIR}/${OUTDIR}
    #cd ${ROOT_DIR}


    # Run CMake to prepare target build/makefiles
    # It uses a 'Makefile' at top cFS dir which is populated form 'cfe/cmake/Makefile.sample'
    make \
    MISSIONCONFIG=${MISSIONCONFIG}      \
    BUILDTYPE=${BUILDTYPE}              \
    SIMULATION=${SIMULATION}            \
    O=${ROOT_DIR}/${OUTDIR}             \
    ${JOBS} -f ${MAKEFILE} prep

    rc=$?

    if [ ! ${rc} -eq 0 ]; then
        echo "Failed make prep. Exit status ${rc}"

        if [ ${THIS_BASH_SCRIPT_SOURCED} -eq 0 ]; then
            exit ${rc}
        else
            return ${rc}
        fi
    fi
fi


make \
    SIMULATION=${SIMULATION}            \
    O=${ROOT_DIR}/${OUTDIR}             \
    ${JOBS} -f ${MAKEFILE} all

rc=$?

if [ ! ${rc} -eq 0 ]; then
    echo "Failed make build. Exit status ${rc}"

    if [ ${THIS_BASH_SCRIPT_SOURCED} -eq 0 ]; then
        exit ${rc}
    else
        return ${rc}
    fi
fi

echo Continue

BUILT_ELF=${ROOT_DIR}/${OUTDIR}/${SIMULATION}/default_cpu1/cpu1/core-cpu1

if [ ! -s ${BUILT_ELF} ]; then
    echo "Build reported success but ${BUILT_ELF} is missing or empty"

    if [ ${THIS_BASH_SCRIPT_SOURCED} -eq 0 ]; then
        exit 1
    else
        return 1
    fi
fi

mkdir -p ${ELF_COPY_DIR} && cp -f ${BUILT_ELF} ${ELF_COPY_DIR}/core-cpu1.elf
rc=$?

if [ ! ${rc} -eq 0 ]; then
    echo "Failed to copy the elf to ${ELF_COPY_DIR}. Exit status ${rc}"

    if [ ${THIS_BASH_SCRIPT_SOURCED} -eq 0 ]; then
        exit ${rc}
    else
        return ${rc}
    fi
fi

echo "Image copied to ${ELF_COPY_DIR}/core-cpu1.elf"

if false; then
    make \
        SIMULATION=${SIMULATION}            \
        O=${ROOT_DIR}/${OUTDIR}             \
        ${JOBS} -f ${MAKEFILE} install

    rc=$?

    if [ ! ${rc} -eq 0 ]; then
        echo "Failed make build. Exit status ${rc}"

        if [ ${THIS_BASH_SCRIPT_SOURCED} -eq 0 ]; then
            exit ${rc}
        else
            return ${rc}
        fi
    fi
fi


if false; then

    make \
        SIMULATION=${SIMULATION}            \
        O=${ROOT_DIR}/${OUTDIR}             \
        ${JOBS} -f ${MAKEFILE} doc

    rc=$?

    if [ ! ${rc} -eq 0 ]; then
        echo "Failed make build. Exit status ${rc}"

        if [ ${THIS_BASH_SCRIPT_SOURCED} -eq 0 ]; then
            exit ${rc}
        else
            return ${rc}
        fi
    fi

fi
