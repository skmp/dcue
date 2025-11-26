PROJECT_NAME = tlj
TEAM_NAME ="the gang"
DISC_SERIAL = HB-TLJD
RELEASE_DATE = 20250401
MKDCDISC_PAD_OPTION=-N

# Available levels - automatically discovered from levels directory
LEVELS := $(notdir $(wildcard ../levels/*))
MAIN_LEVEL ?= whitewalls

# Object file directory
OBJ_DIR = obj
GEN_DIR = ../gen

all: $(foreach level,$(LEVELS),tlj-$(level).elf tlj-sim-$(level).elf) repacker.elf

DATA_DIR=repack-data/tlj

# include common.mk
include reactphysics3d.mk

# Convert RP3D_OBJECTS to source files
RP3D_SOURCES = $(RP3D_OBJECTS:.o=.cpp)

# Common source files shared across all levels
COMMON_SRCS = \
	../main.cpp \
	../audio_driver.cpp \
	../pavo/pavo.cpp \
	../vendor/gldc/alloc.cpp \
	../vendor/dca3/thread.cpp \
	$(GEN_DIR)/level_loader.cpp

# Generated level.cpp files - placed in levels directory for simplicity
GENERATED_LEVEL_CPPS := $(foreach level,$(LEVELS),../levels/$(level)/level.cpp)

# Rule to generate level.cpp files
$(GEN_DIR)/levels/%/level.cpp:
	@mkdir -p $(dir $@)
	@echo 'const char* LEVEL_NAME = "$*";' > $@

# Level-specific source files template
define LEVEL_SRCS
$(GEN_DIR)/levels/$(1)/level.cpp \
../levels/$(1)/hierarchy.cpp \
../levels/$(1)/components.cpp \
../levels/$(1)/animations.cpp \
../levels/$(1)/cameras.cpp \
../levels/$(1)/lights.cpp \
../levels/$(1)/audio_sources.cpp \
../levels/$(1)/audio_clips.cpp \
../levels/$(1)/scripts.cpp \
../levels/$(1)/physics.cpp \
../levels/$(1)/fonts.cpp \
../levels/$(1)/flowmachines.cpp
endef

# Simulator-only source files
SIM_ONLY_SRCS = \
	../vendor/koshle/hlekos.c \
	../vendor/koshle/hlematrix3d.c \
	../vendor/koshle/hlepvr_mem.c \
	../vendor/koshle/hlepvr_prim.c \
	../vendor/koshle/hlepvr_scene.c \
	../vendor/koshle/hlepvr_misc.c \
	../vendor/koshle/hlepvr_init_term.c \
	../vendor/koshle/hlepvr_buffers.c \
	../vendor/koshle/hlepvr_irq.c \
	../vendor/koshle/hlepvr_fog.c \
	../vendor/emu/emu/window.cpp \
	../vendor/emu/lxdream/tacore.cpp \
	../vendor/emu/refsw/pvr_mem.cpp \
	../vendor/emu/refsw/pvr_regs.cpp \
	../vendor/emu/refsw/refsw_lists.cpp \
	../vendor/emu/refsw/refsw_tile.cpp \
	../vendor/emu/refsw/TexUtils.cpp

# Convert source to object path in OBJ_DIR
src_to_obj = $(OBJ_DIR)/$(1)/$(patsubst ../%,%,$(2:.cpp=.o))
src_to_obj_c = $(OBJ_DIR)/$(1)/$(patsubst ../%,%,$(2:.c=.o))

CFLAGS += -MMD -MP

CXXFLAGS += \
	-MMD -MP -ffunction-sections -fdata-sections -ffast-math \
	-fmerge-all-constants -fomit-frame-pointer  -std=gnu++20 \
	-fno-exceptions -fno-rtti -fno-PIC -Wno-write-strings \
	-Wno-deprecated-enum-enum-conversion -Wno-deprecated-enum-float-conversion \
	-Wno-multichar -Wno-unused-value -Wno-char-subscripts -Wno-reorder \
	-Wno-unused-function -Wno-class-memaccess -fno-permissive \
	-fno-asynchronous-unwind-tables -fno-non-call-exceptions \
	-fno-strict-aliasing -fwrapv -Wno-unknown-pragmas \
	-fcoroutines

KOS_CPPFLAGS += -fbuiltin -ffast-math -ffp-contract=fast \
	-mfsrra -mfsca -ml -fipa-pta -fno-enforce-eh-specs

# Repacker-specific flags for dependency generation
REPACKER_CFLAGS = -MMD -MP
REPACKER_CXXFLAGS = -MMD -MP

ifdef KOS_BASE
include $(KOS_BASE)/Makefile.rules
else
$(warning "KOS_BASE is not set. Only prebuilt targets will work.")
endif

$(GEN_DIR)/level_loader.cpp: ../level_loader.s
	mkdir -p $(GEN_DIR)
	kos-as -o level_loader.o ../level_loader.s
	sh-elf-ld -m shlelf -Ttext=0x8C008000 -e _start -o level_loader.elf level_loader.o
	kos-objcopy -O binary level_loader.elf level_loader.bin
	xxd -i level_loader.bin > $(GEN_DIR)/level_loader.cpp

# Build rules for SH4 objects
$(OBJ_DIR)/sh4/%.o: ../%.cpp
	@mkdir -p $(dir $@)
	kos-c++ $(CXXFLAGS) $(CPPFLAGS) $(RP3D_INCLUDE_DIRS) -I../ -DDC_SH4=1 -c $< -o $@

$(OBJ_DIR)/sh4/%.o: ../%.c
	@mkdir -p $(dir $@)
	kos-cc $(CFLAGS) $(CPPFLAGS) -I../ -DDC_SH4=1 -c $< -o $@

# Build rules for simulator objects
$(OBJ_DIR)/sim/%.o: ../%.cpp
	@mkdir -p $(dir $@)
	$(CXX) -c -O0 -g -fno-pic -no-pie -o $@ $(CXXFLAGS) -I../vendor/koshle -I../vendor/emu -I../ $(RP3D_INCLUDE_DIRS) -DDC_SIM $<

$(OBJ_DIR)/sim/%.o: ../%.c
	@mkdir -p $(dir $@)
	$(CC) -c -O0 -g -fno-pic -no-pie -o $@ $(CFLAGS) -I../vendor/koshle -I../vendor/emu -I../ $(RP3D_INCLUDE_DIRS) -DDC_SIM $<

# Optimized simulator objects for some vendor files
$(OBJ_DIR)/sim/vendor/emu/lxdream/%.o: ../vendor/emu/lxdream/%.cpp
	@mkdir -p $(dir $@)
	$(CXX) -c -O3 -g -fno-pic -no-pie -o $@ $(CXXFLAGS) -I../vendor/koshle -I../vendor/emu -I../ $(RP3D_INCLUDE_DIRS) -DDC_SIM $<

$(OBJ_DIR)/sim/vendor/emu/refsw/%.o: ../vendor/emu/refsw/%.cpp
	@mkdir -p $(dir $@)
	$(CXX) -c -O3 -g -fno-pic -no-pie -o $@ $(CXXFLAGS) -I../vendor/koshle -I../vendor/emu -I../ $(RP3D_INCLUDE_DIRS) -DDC_SIM $<

pvrtex:
	$(MAKE) -C ../vendor/pvrtex

# Per-level build targets
define LEVEL_TARGET_RULES

# Generate object file lists for this level
LEVEL_$(1)_SH4_OBJS = \
	$$(foreach src,$$(COMMON_SRCS),$$(if $$(filter %.cpp,$$(src)),$$(OBJ_DIR)/sh4/$$(patsubst ../%,%,$$(src:.cpp=.o)),$$(OBJ_DIR)/sh4/$$(patsubst ../%,%,$$(src:.c=.o)))) \
	$$(foreach src,$$(call LEVEL_SRCS,$(1)),$$(OBJ_DIR)/sh4/$$(patsubst ../%,%,$$(src:.cpp=.o))) \
	$$(foreach src,$$(RP3D_SOURCES),$$(OBJ_DIR)/sh4/$$(patsubst ../%,%,$$(src:.cpp=.o)))

LEVEL_$(1)_SIM_OBJS = \
	$$(foreach src,$$(COMMON_SRCS),$$(if $$(filter %.cpp,$$(src)),$$(OBJ_DIR)/sim/$$(patsubst ../%,%,$$(src:.cpp=.o)),$$(OBJ_DIR)/sim/$$(patsubst ../%,%,$$(src:.c=.o)))) \
	$$(foreach src,$$(call LEVEL_SRCS,$(1)),$$(OBJ_DIR)/sim/$$(patsubst ../%,%,$$(src:.cpp=.o))) \
	$$(foreach src,$$(RP3D_SOURCES),$$(OBJ_DIR)/sim/$$(patsubst ../%,%,$$(src:.cpp=.o))) \
	$$(foreach src,$$(SIM_ONLY_SRCS),$$(if $$(filter %.cpp,$$(src)),$$(OBJ_DIR)/sim/$$(patsubst ../%,%,$$(src:.cpp=.o)),$$(OBJ_DIR)/sim/$$(patsubst ../%,%,$$(src:.c=.o))))

# Dependencies for this level
LEVEL_$(1)_SH4_DEPS = $$(LEVEL_$(1)_SH4_OBJS:.o=.d)
LEVEL_$(1)_SIM_DEPS = $$(LEVEL_$(1)_SIM_OBJS:.o=.d)

tlj-$(1).elf: $$(LEVEL_$(1)_SH4_OBJS)
	kos-c++ -o $$@ $$^ -Wl,--gc-sections -Wl,--as-needed -Wl,-Map,$$(OBJ_DIR)/output-$(1).map
	@echo && echo && echo "*** Build Completed Successfully ($$@) ***" && echo && echo

tlj-sim-$(1).elf: $$(LEVEL_$(1)_SIM_OBJS)
	$$(CXX) -fno-pic -no-pie -o $$@ $$^ -lX11
	@echo && echo && echo "*** Build Completed Successfully ($$@) ***" && echo && echo

.PHONY: $(1) $(1)-sim
$(1): tlj-$(1).elf
$(1)-sim: tlj-sim-$(1).elf

-include $$(LEVEL_$(1)_SH4_DEPS)
-include $$(LEVEL_$(1)_SIM_DEPS)

endef

$(foreach level,$(LEVELS),$(eval $(call LEVEL_TARGET_RULES,$(level))))

# Build all level ELFs for CDI
ALL_LEVEL_ELFS := $(foreach level,$(LEVELS),tlj-$(level).elf)
CDI_LEVEL_ELFS := $(foreach level,$(LEVELS),$(DATA_DIR)/$(level)/tlj-$(level).bin)

# Copy level ELFs to DATA_DIR for CDI packaging
define COPY_LEVEL_ELF_RULE
$$(DATA_DIR)/$(1)/tlj-$(1).bin: tlj-$(1).elf
	@mkdir -p $$(dir $$@)
	kos-objcopy -R .stack -O binary $$< $$@
endef

$(foreach level,$(LEVELS),$(eval $(call COPY_LEVEL_ELF_RULE,$(level))))

# Build rules for repacker objects
$(OBJ_DIR)/repacker/%.o: ../%.c
	@mkdir -p $(dir $@)
	$(CC) -c -O3 -g -fno-pic -no-pie $(REPACKER_CFLAGS) -o $@ -I../vendor/koshle -I../vendor/emu -I../ -I../vendor/TriStripper/include -DDC_REPACKER $<

$(OBJ_DIR)/repacker/%.o: ../%.cpp
	@mkdir -p $(dir $@)
	$(CXX) -c -O3 -g -fno-pic -no-pie $(REPACKER_CXXFLAGS) -o $@ -I../vendor/koshle -I../vendor/emu -I../ -I../vendor/TriStripper/include -DDC_REPACKER $<

REPACKER_SRCS= \
	../tools/repacker.cpp \
	../vendor/dca3/vq.c \
	../vendor/TriStripper/src/connectivity_graph.cpp \
	../vendor/TriStripper/src/policy.cpp \
	../vendor/TriStripper/src/tri_stripper.cpp \
	../vendor/hmm/base.cpp \
	../vendor/hmm/blur.cpp \
	../vendor/hmm/heightmap.cpp \
	../vendor/hmm/triangulator.cpp

REPACKER_OBJS = $(foreach src,$(REPACKER_SRCS),$(if $(filter %.cpp,$(src)),$(OBJ_DIR)/repacker/$(patsubst ../%,%,$(src:.cpp=.o)),$(OBJ_DIR)/repacker/$(patsubst ../%,%,$(src:.c=.o))))
REPACKER_DEPS = $(REPACKER_OBJS:.o=.d)

repacker.elf: $(REPACKER_OBJS) | pvrtex
	$(CXX) -g -fno-pic -no-pie -o $@ $(CXXFLAGS) -DDC_REPACKER $(REPACKER_OBJS) -lmeshoptimizer

-include $(REPACKER_DEPS)

# Repacker target for each level
define REPACK_LEVEL_RULE
$$(DATA_DIR)/$(1)/dream.ndt: repacker.elf ../levels/$(1)/dream.dat
	@mkdir -p $$(dir $$@)
	./repacker.elf ../levels/$(1)/dream.dat $$@
endef

$(foreach level,$(LEVELS),$(eval $(call REPACK_LEVEL_RULE,$(level))))

# All repacked dream files
REPACKED_DREAMS := $(foreach level,$(LEVELS),$(DATA_DIR)/$(level)/dream.ndt)

# Force repacker to run sequentially (not in parallel)
.NOTPARALLEL: $(REPACKED_DREAMS)

aud2adpcm: ../vendor/dca3/aud2adpcm.c
	$(CC) -o $@ -O3 -g $< -I../vendor/minimp3

assets: $(REPACKED_DREAMS) repack-data/fonts.repacked repack-data/audio.repacked
	@echo "*** All assets repacked ***"

$(PROJECT_NAME).cdi: $(CDI_LEVEL_ELFS) assets
	mkdcdisc -e tlj-$(MAIN_LEVEL).elf -o $(PROJECT_NAME).cdi -d $(DATA_DIR)/ $(MKDCDISC_PAD_OPTION) -n $(PROJECT_NAME) -a $(TEAM_NAME) -s $(DISC_SERIAL) -r $(RELEASE_DATE)

sim: $(foreach level,$(LEVELS),tlj-sim-$(level).elf) assets
	@echo && echo && echo "*** Build Completed Successfully (simulator builds) ***" && echo && echo

cdi: $(PROJECT_NAME).cdi
	@echo && echo && echo "*** Build Completed Successfully ($(PROJECT_NAME).cdi) ***" && echo && echo

#### Level font files
LEVEL_FONT_PNGS := $(wildcard ../levels/*/fonts/font_*.png)

# Transform: ../levels/X/fonts/Y.png → repack-data/tlj/X/fonts/Y.pvr
pvr_target = $(patsubst ../levels/%.png,repack-data/tlj/%.pvr,$(1))
# Transform: ../levels/X/fonts/Y.png → repack-data/X/fonts/Y.png (temp working copy)
tmp_file = $(patsubst ../levels/%,repack-data/%,$(1))

LEVEL_FONT_PVRS := $(foreach f,$(LEVEL_FONT_PNGS),$(call pvr_target,$(f)))

define FONT_RULE
$(call pvr_target,$(1)): $(1) | pvrtex
	@mkdir -p $$(dir $$@) $$(dir $(call tmp_file,$(1)))
	cp $$< $(call tmp_file,$(1))
	convert $(call tmp_file,$(1)) -channel RGB -negate +channel $(call tmp_file,$(1))
	../vendor/pvrtex/pvrtex -i $(call tmp_file,$(1)) -o $$@ -c small -d
endef

$(foreach f,$(LEVEL_FONT_PNGS),$(eval $(call FONT_RULE,$(f))))

repack-data/fonts.repacked: $(LEVEL_FONT_PVRS)
	@echo "*** Repacked all level fonts ***"
	@touch $@

#### Audio files
LEVEL_AUDIO_WAVS := $(wildcard ../levels/*/audio/*.wav)

# Transform: ../levels/X/audio/Y.wav → repack-data/tlj/X/audio/Y.raw
raw_target = $(patsubst ../levels/%.wav,repack-data/tlj/%.raw,$(1))

LEVEL_AUDIO_RAWS := $(foreach f,$(LEVEL_AUDIO_WAVS),$(call raw_target,$(f)))

define AUDIO_RULE
$(call raw_target,$(1)): $(1) | aud2adpcm
	@mkdir -p $$(dir $$@)
	./aud2adpcm -rawm $$< $$@
endef

$(foreach f,$(LEVEL_AUDIO_WAVS),$(eval $(call AUDIO_RULE,$(f))))

repack-data/audio.repacked: $(LEVEL_AUDIO_RAWS)
	@echo "*** Repacked Audio ***"
	@touch $@

.PHONY: pvrtex cdi sim assets $(foreach level,$(LEVELS),$(level) $(level)-sim)


clean:
	-rm -rf $(OBJ_DIR)
	-rm -f $(foreach level,$(LEVELS),tlj-$(level).elf tlj-sim-$(level).elf)
	-rm -f $(CDI_LEVEL_ELFS)
	-rm -f repacker.elf aud2adpcm
	-rm -f $(PROJECT_NAME).cdi