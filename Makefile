SRC_DIR  := src
MAIN     := mario.asm
OUT      := MARIO.COM
NASM     := nasm
FLAGS    := -f bin -O2

.PHONY: all clean run

all: $(OUT)

$(OUT): $(SRC_DIR)/$(MAIN) $(wildcard $(SRC_DIR)/*.inc)
	cd $(SRC_DIR) && $(NASM) $(FLAGS) $(MAIN) -o ../$(OUT)

clean:
	rm -f $(OUT) *.lst *.map

run: $(OUT)
	dosbox -c "mount c ." -c "c:" -c "$(OUT)"