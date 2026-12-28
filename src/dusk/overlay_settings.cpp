#include "dusk/overlay_settings.hpp"

#ifdef DUSK_STARLET
#include "dusk/settings.h"

#include <array>
#include <atomic>

// The ABI of integrations/aurora/starlet_backend/backend.hpp in Starlet.
extern "C" {
typedef struct aurora_starlet_option {
    const char* page_key;
    const char* page_label;
    int type;
    const char* key;
    const char* label;
    const char* help;
    int default_value;
    const char* const* choices;
    unsigned choice_count;
    int (*on_change)(int value, void* user);
    void* user;
} aurora_starlet_option;
int aurora_starlet_overlay_option(const aurora_starlet_option* option);
}

namespace dusk::overlay_settings {
namespace {

constexpr int no_change = -1;

struct Toggle {
    const char* key;
    const char* label;
    const char* help;
    ConfigVar<bool>& setting;
    std::atomic<int> pending{no_change};
};

std::array<Toggle, 8>& toggles() {
    auto& game = getSettings().game;
    static std::array<Toggle, 8> list{{
        {"free_camera", "Free camera",
            "Right stick moves the camera freely; up at rest opens first person", game.freeCamera},
        {"camera_invert_x", "Invert camera X",
            "Right stick left/right turns the camera the other way", game.invertCameraXAxis},
        {"camera_invert_y", "Invert camera Y",
            "Right stick up/down moves the camera the other way (with Free camera on)",
            game.invertCameraYAxis},
        {"aim_invert_y", "Invert aiming Y",
            "Left stick up/down aims the other way in first-person views",
            game.invertFirstPersonYAxis},
        {"instant_text", "Hold B for instant text", "Holding B shows and skips messages at once",
            game.instantText},
        {"fast_climbing", "Faster climbing", "Quicker climbing on ladders and vines",
            game.fastClimbing},
        {"hold_to_mash", "Hold to mash", "Hold the button instead of pressing it again and again",
            game.holdToMash},
        {"quick_transform", "Quick transform",
            "R2 and Y change between human and wolf, once Midna can do it",
            game.enableQuickTransform},
    }};
    return list;
}

int store(int value, void* target) {
    static_cast<std::atomic<int>*>(target)->store(value);
    return 0;
}

}  // namespace

void add_options() {
    for (auto& toggle : toggles()) {
        const aurora_starlet_option option{"game", "Game", 0, toggle.key, toggle.label, toggle.help,
            toggle.setting.getValue() ? 1 : 0, nullptr, 0, store, &toggle.pending};
        aurora_starlet_overlay_option(&option);
    }
}

void apply() {
    for (auto& toggle : toggles()) {
        const int value = toggle.pending.exchange(no_change);
        if (value != no_change && toggle.setting.getValue() != (value != 0)) {
            toggle.setting.setValue(value != 0, false);
        }
    }
}

}  // namespace dusk::overlay_settings
#else
namespace dusk::overlay_settings {
void add_options() {}
void apply() {}
}  // namespace dusk::overlay_settings
#endif
