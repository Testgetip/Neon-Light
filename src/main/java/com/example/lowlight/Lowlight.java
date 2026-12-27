package com.example.lowlight;

import com.example.lowlight.mixin.GameRendererAccessor;
import com.mojang.blaze3d.platform.InputConstants;
import net.fabricmc.api.ClientModInitializer;
import net.fabricmc.fabric.api.client.event.lifecycle.v1.ClientTickEvents;
import net.fabricmc.fabric.api.client.keybinding.v1.KeyBindingHelper;
import net.minecraft.client.KeyMapping;
import net.minecraft.resources.Identifier;
import org.lwjgl.glfw.GLFW;

public class Lowlight implements ClientModInitializer {
    public static Config config;

    @Override
    public void onInitializeClient() {
        config = Config.load();
        KeyMapping.Category category = KeyMapping.Category.register(
                Identifier.fromNamespaceAndPath("lowlight", "main"));
        KeyMapping menu = KeyBindingHelper.registerKeyBinding(new KeyMapping(
                "key.lowlight.menu", InputConstants.Type.KEYSYM, GLFW.GLFW_KEY_RIGHT_SHIFT, category));

        ClientTickEvents.END_CLIENT_TICK.register(client -> {
            while (menu.consumeClick()) {
                client.setScreen(new NeonScreen());
            }
            if (client.level == null) return;
            int n = (config.glow ? 1 : 0) + (config.colors ? 2 : 0) + (config.vignette ? 4 : 0)
                    + (config.godRays ? 8 : 0);
            Identifier current = client.gameRenderer.currentPostEffect();
            if (n == 0) {
                if (current != null && current.getNamespace().equals("lowlight")) {
                    client.gameRenderer.clearPostEffect();
                }
                return;
            }
            Identifier wanted = Identifier.fromNamespaceAndPath("lowlight", "fx" + n);
            if (!wanted.equals(current)) {
                ((GameRendererAccessor) client.gameRenderer).lowlight$setPostEffect(wanted);
            }
        });
    }
}
