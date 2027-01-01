.PHONY: setup harness configure monitor clean

UV := uv
MESHTASTIC := meshtastic
REGION := EU_433
MODEM_PRESET := LONG_FAST

# --- Python tooling (WireViz) ---

setup:
	$(UV) sync

harness: setup
	$(UV) run wireviz hardware/harness.yml -f ps -o docs -O harness

# --- Node, over USB ---

# One command for both settings: changing the region reboots the node.
configure:
	$(MESHTASTIC) --set lora.region $(REGION) --set lora.modem_preset $(MODEM_PRESET)

monitor:
	$(MESHTASTIC) --noproto

# --- Cleanup ---

clean:
	rm -rf .venv
