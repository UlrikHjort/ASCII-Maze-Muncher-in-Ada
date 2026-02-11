# Makefile for Maze Muncher


GNATMAKE = gnatmake
GNATCLEAN = gnatclean


SRC_DIR = src
BIN_DIR = bin


MAIN = maze_muncher


TARGET = $(BIN_DIR)/$(MAIN)


GNATFLAGS = -I../src


all: $(TARGET)


$(TARGET): $(SRC_DIR)/*.adb $(SRC_DIR)/*.ads | $(BIN_DIR)
	@echo "Building Maze Muncher..."
	cd $(SRC_DIR) && $(GNATMAKE) $(MAIN).adb $(GNATFLAGS) -o ../$(TARGET)
	@echo "Build complete! Executable: $(TARGET)"


$(BIN_DIR):
	mkdir -p $(BIN_DIR)


run: $(TARGET)
	@echo "Starting Maze Muncher..."
	@$(TARGET)


clean:
	@echo "Cleaning build artifacts..."
	rm -f $(SRC_DIR)/*.o $(SRC_DIR)/*.ali
	@echo "Clean complete."


distclean: clean
	@echo "Removing executable..."
	rm -f $(TARGET)
	@echo "Dist-clean complete."


install: $(TARGET)
	@echo "Installing Maze Muncher..."
	install -m 755 $(TARGET) /usr/local/bin/$(MAIN)
	@echo "Installed to /usr/local/bin/$(MAIN)"


uninstall:
	@echo "Uninstalling Maze Muncher..."
	rm -f /usr/local/bin/$(MAIN)
	@echo "Uninstalled."


help:
	@echo "Maze Muncher - Makefile targets:"
	@echo "  make          - Build the game"
	@echo "  make run      - Build and run the game"
	@echo "  make clean    - Remove build artifacts"
	@echo "  make distclean- Remove all generated files"
	@echo "  make install  - Install to /usr/local/bin (requires sudo)"
	@echo "  make uninstall- Uninstall from /usr/local/bin (requires sudo)"
	@echo "  make help     - Show this help message"

.PHONY: all run clean distclean install uninstall help
