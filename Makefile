PROJECT = uart_echo

# Toolchain
CC = arm-none-eabi-gcc
AS = arm-none-eabi-gcc -x assembler-with-cpp
OBJCOPY = arm-none-eabi-objcopy
CFLAGS = -mcpu=cortex-m4 -mthumb -O0 -Wall -ffreestanding -g
CFLAGS += -I./ \
          -I./Drivers/CMSIS/Include \
          -I./Drivers/CMSIS/Device/ST/STM32G4xx/Include \
          -DSTM32G474xx

LDFLAGS = -T stm32g474re.ld -Wl,-Map=$(PROJECT).map,--gc-sections

# Source files (no HAL here, only startup + main)
SRCS = main.c \
       startup_stm32g474re.c

OBJS = $(SRCS:.c=.o)

# Default build
all: $(PROJECT).elf $(PROJECT).bin $(PROJECT).hex

# ELF target
$(PROJECT).elf: $(OBJS)
	$(CC) $(CFLAGS) -o $@ $^ $(LDFLAGS)

# Binary for flashing
$(PROJECT).bin: $(PROJECT).elf
	$(OBJCOPY) -O binary $< $@

# Intel HEX file
$(PROJECT).hex: $(PROJECT).elf
	$(OBJCOPY) -O ihex $< $@

# Flash to STM32
flash: $(PROJECT).bin
	st-flash write $(PROJECT).bin 0x8000000

# Cleanup
clean:
	rm -f $(OBJS) $(PROJECT).elf $(PROJECT).bin $(PROJECT).hex $(PROJECT).map

