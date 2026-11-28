"use strict";

const { execFile } = require("child_process");
const vscode = require("vscode");

const OPEN_BIN = "/usr/bin/open";

function toPath(value) {
  if (!value) return "";
  if (typeof value === "string") return value;
  if (typeof value.fsPath === "string") return value.fsPath;
  if (typeof value.path === "string") return value.path;
  return "";
}

function selectedPaths(arg) {
  if (Array.isArray(arg)) {
    return arg.map(toPath).filter(Boolean);
  }
  const direct = toPath(arg);
  if (direct) return [direct];
  const active = vscode.window.activeTextEditor;
  return active ? [active.document.uri.fsPath] : [];
}

function openWithApp(app, filePath) {
  return new Promise((resolve) => {
    execFile(OPEN_BIN, ["-a", app, filePath], (error) => {
      if (error) {
        vscode.window.showErrorMessage(`打开失败（${app}）: ${error.message}`);
      }
      resolve();
    });
  });
}

async function openAll(app, arg) {
  const paths = selectedPaths(arg);
  if (paths.length === 0) {
    vscode.window.showWarningMessage("没有可打开的文件。");
    return;
  }
  for (const filePath of paths) {
    await openWithApp(app, filePath);
  }
}

function configString(key, fallback) {
  const value = vscode.workspace.getConfiguration("trae-open-with").get(key);
  return typeof value === "string" && value.trim() ? value.trim() : fallback;
}

function activate(context) {
  context.subscriptions.push(
    vscode.commands.registerCommand("trae-open-with.openBrowser", (arg) => {
      const app = configString("browserApp", "Microsoft Edge");
      return openAll(app, arg);
    }),
    vscode.commands.registerCommand("trae-open-with.openWps", (arg) => {
      const app = configString("wpsApp", "wpsoffice");
      return openAll(app, arg);
    }),
  );
}

function deactivate() {}

module.exports = { activate, deactivate };
