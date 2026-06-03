import { basename } from "node:path";
import {
  createLocalBashOperations,
  type ExtensionAPI,
} from "@mariozechner/pi-coding-agent";

function shellQuote(value: string) {
  return `'${value.replaceAll("'", `'\\''`)}'`;
}

function getZshPath() {
  if (process.env.PI_USER_BASH_SHELL) return process.env.PI_USER_BASH_SHELL;
  if (process.env.SHELL && basename(process.env.SHELL) === "zsh") {
    return process.env.SHELL;
  }
  return "/bin/zsh";
}

export default function (pi: ExtensionAPI) {
  const local = createLocalBashOperations();

  pi.on("user_bash", () => {
    return {
      operations: {
        exec(command, cwd, options) {
          // Run zsh in non-interactive command mode (-c), but explicitly source
          // the user's rc files first so aliases, functions, and env vars work.
          // Stderr is suppressed only during sourcing to avoid noise from
          // interactive-only directives (zle, setopt monitor, prompt plugins).
          // The actual command's stderr passes through normally.
          const zshCommand = `exec ${shellQuote(getZshPath())} -c ${shellQuote(
            `source ~/.zshenv 2>/dev/null; source ~/.zprofile 2>/dev/null; source ~/.zshrc 2>/dev/null; ${command}`,
          )}`;
          return local.exec(zshCommand, cwd, options);
        },
      },
    };
  });
}
