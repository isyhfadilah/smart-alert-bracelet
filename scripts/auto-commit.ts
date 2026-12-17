import { spawnSync } from "node:child_process";

const pollIntervalMs = 1_000;
const quietPeriodMs = 3_000;

function git(args: string[]): string {
  const result = spawnSync("git", args, {
    encoding: "utf8",
    windowsHide: true,
  });

  if (result.error) {
    throw result.error;
  }

  if (result.status !== 0) {
    throw new Error(result.stderr.trim() || `git ${args[0]} failed`);
  }

  return result.stdout;
}

function getStatus(): string {
  return git(["status", "--porcelain=v1", "-z", "--untracked-files=all"]);
}

function getChanges(): Array<{ status: string; path: string }> {
  const output = git(["diff", "--cached", "--name-status", "-z"]);
  const fields = output.split("\0").filter(Boolean);
  const changes: Array<{ status: string; path: string }> = [];

  for (let index = 0; index < fields.length; ) {
    const status = fields[index++];
    const path = fields[index++];

    if (!status || !path) {
      throw new Error("Could not read staged change details from Git.");
    }

    if (status.startsWith("R") || status.startsWith("C")) {
      const destination = fields[index++];
      if (!destination) {
        throw new Error("Could not read renamed file details from Git.");
      }
      changes.push({ status, path: destination });
    } else {
      changes.push({ status, path });
    }
  }

  return changes;
}

function getCommitMessage(changes: Array<{ status: string; path: string }>) {
  const paths = changes.map(({ path }) => path);
  const allDocs = paths.every((path) =>
    /^(docs\/|readme(?:\.|$))|\.md$/i.test(path),
  );
  const allTests = paths.every((path) =>
    /(^|\/)(__tests__|tests?)(\/|$)|\.(test|spec)\./i.test(path),
  );
  const allAdded = changes.every(({ status }) => status.startsWith("A"));
  const allDeleted = changes.every(({ status }) => status.startsWith("D"));
  const allSourceCode = paths.every((path) =>
    /\.(c|cc|cpp|css|html|ino|js|jsx|py|ts|tsx)$/i.test(path),
  );
  const type = allDocs
    ? "docs"
    : allTests
      ? "test"
      : allAdded && allSourceCode
        ? "feat"
        : "chore";
  const action = allAdded ? "add" : allDeleted ? "remove" : "update";
  const directories = paths.map((path) => path.replace(/\\/g, "/").split("/").slice(0, -1).join("/"));
  const commonDirectory =
    directories.length > 0 && directories.every((directory) => directory === directories[0])
      ? directories[0]
      : "";
  const scope = commonDirectory.split("/").filter(Boolean).pop();
  const subjectFiles = paths.map((path) => path.replace(/\\/g, "/").split("/").pop()!);
  const normalizedScope = scope?.toLowerCase().replace(/[^a-z0-9-]+/g, "-");
  const scopeLabel = normalizedScope && normalizedScope !== type ? `(${normalizedScope})` : "";
  const subject =
    subjectFiles.length <= 2
      ? `${action} ${subjectFiles.join(" and ")}`
      : `${action} ${subjectFiles.length} files${scope ? ` in ${scope}` : ""}`;
  const header = `${type}${scopeLabel}: ${subject}`;
  const body = `Changed files:\n${paths.map((path) => `- ${path}`).join("\n")}`;

  return [header, body].join("\n\n");
}

function commitChanges(): void {
  git(["add", "-A"]);
  const changes = getChanges();
  if (changes.length > 0) {
    const message = getCommitMessage(changes);
    git(["commit", "-m", message]);
    console.log(`Committed:\n${message.split("\n")[0]}`);
  }
}

async function main(): Promise<void> {
  git(["rev-parse", "--show-toplevel"]);
  let lastStatus = getStatus();
  let lastChangeAt = Date.now();
  let retryAt = 0;

  console.log("Auto-commit is running. Changes are committed locally after 3 seconds of inactivity.");
  console.log("Press Ctrl+C to stop. No push will be performed.");

  while (true) {
    await Bun.sleep(pollIntervalMs);

    try {
      const status = getStatus();
      if (status !== lastStatus) {
        lastStatus = status;
        lastChangeAt = Date.now();
        retryAt = 0;
      }

      if (status && Date.now() - lastChangeAt >= quietPeriodMs && Date.now() >= retryAt) {
        commitChanges();
        const newStatus = getStatus();
        if (newStatus !== lastStatus) {
          lastStatus = newStatus;
          lastChangeAt = Date.now();
        }
      }
    } catch (error) {
      console.error("Auto-commit failed:", error);
      retryAt = Date.now() + 5_000;
    }
  }
}

main().catch((error) => {
  console.error("Could not start auto-commit:", error);
  process.exitCode = 1;
});
