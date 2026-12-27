package com.example.lowlight;

import com.example.lowlight.mixin.GameRendererAccessor;
import com.mojang.blaze3d.platform.InputConstants;
import net.fabricmc.api.ClientModInitializer;
import net.fabricmc.fabric.api.client.event.lifecycle.v1.ClientTickEvents;
import net.fabricmc.fabric.api.client.keybinding.v1.KeyBindingHelper;
import net.minecraft.client.KeyMapping;
import net.minecraft.network.chat.Component;
import net.minecraft.resources.Identifier;
import org.lwjgl.glfw.GLFW;

public class Lowlight implements ClientModInitializer {
    public static Config config;

    @Override
    public void onInitializeClient() {
        config = Config.load();
        KeyMapping.Category category = KeyMapping.Category.register(
                Identifier.fromNamespaceAndPath("lowlight", "main"));
        KeyMapping toggle = KeyBindingHelper.registerKeyBinding(new KeyMapping(
                "key.lowlight.tsr", InputConstants.Type.KEYSYM, GLFW.GLFW_KEY_K, category));

        KeyMapping colorKey = KeyBindingHelper.registerKeyBinding(new KeyMapping(
                "key.lowlight.color", InputConstants.Type.KEYSYM, GLFW.GLFW_KEY_G, category));
        Identifier color = Identifier.fromNamespaceAndPath("lowlight", "color");
        boolean[] colorOn = { true };

        ClientTickEvents.END_CLIENT_TICK.register(client -> {
            while (colorKey.consumeClick()) {
                colorOn[0] = !colorOn[0];
                if (!colorOn[0]) client.gameRenderer.clearPostEffect();
            }
            if (colorOn[0] && client.level != null && !color.equals(client.gameRenderer.currentPostEffect())) {
                ((GameRendererAccessor) client.gameRenderer).lowlight$setPostEffect(color);
            }
            while (toggle.consumeClick()) {
                config.tsr = !config.tsr;
                config.save();
                if (client.player != null) {
                    client.player.displayClientMessage(Component.literal(
                            "TSR setting: " + (config.tsr ? "on" : "off") + " (not rendering yet)"), true);
                }
            }
        });
    }
}
