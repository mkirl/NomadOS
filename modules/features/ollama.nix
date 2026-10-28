{ ... }: {
  flake.nixosModules.ollama = { pkgs, ... }: {
    services.ollama = {
      enable = true;
      package = pkgs.ollama-cuda;
      host = "0.0.0.0";
      loadModels = [ "hf.co/unsloth/Qwen3.8-27B-GGUF:UD-IQ3_S" ];
      environmentVariables = {
        OLLAMA_CONTEXT_LENGTH = "65536";
        OLLAMA_FLASH_ATTENTION = "1";
        OLLAMA_KV_CACHE_TYPE = "q8_0";
      };
    };

    environment.systemPackages = [ pkgs.ollama-cuda ];
    networking.firewall.interfaces."tailscale0".allowedTCPPorts = [ 11434 ];
  };
}
