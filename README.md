# Arukimaker

OpenSCAD models and reference meshes. See the [Aztec death whistle project](projects/aztec-death-whistle/docs/acoustic-core-report.md) for its acoustic core designer.

## Git LFS

Git commits contain small LFS pointers for the reference meshes. Git LFS stores the STL data separately. Local OpenSCAD exports under `stls/` are ignored.

### Add and commit reference files

1. [Install Git LFS](https://git-lfs.com/), then enable it from the repository root.

   ```bash
   git lfs version
   git lfs install --local
   ```

2. Register a pattern when adding a new reference folder. Replace `projects/example/res/` with the actual folder. Quote the pattern so that Git LFS receives the wildcard.

   ```bash
   git lfs track "projects/example/res/*.stl"
   ```

   The [existing rule](.gitattributes) already covers STL files in `projects/aztec-death-whistle/res/`. New files in that folder use the same rule.

3. Check that the rule matches, then stage the rule and the files. This example stages the whistle's reference meshes. For another project, use its folder or the individual files you want to commit.

   ```bash
   git check-attr filter -- projects/aztec-death-whistle/res/aztec-death-whistle.stl
   git add -- .gitattributes projects/aztec-death-whistle/res/*.stl
   git lfs ls-files
   ```

   `git check-attr` should report `filter: lfs`. After staging, `git lfs ls-files` should list the new files. To check the actual staged pointer, run the following command. It prints a confirmation on success.

   ```bash
   git show :projects/aztec-death-whistle/res/aztec-death-whistle.stl |
     git lfs pointer --check --stdin && echo "Valid LFS pointer"
   ```

4. Review the staged files, then commit. Git includes everything currently staged.

   ```bash
   git diff --cached --stat
   git commit -m "Add Aztec whistle reference meshes"
   ```

   When you publish the commit to an LFS-enabled remote, the Git LFS pre-push hook uploads the mesh data.

### Clone and download the meshes

With Git LFS installed, replace `OWNER` with the repository owner and run:

```bash
git clone "https://github.com/OWNER/arukimaker.git"
cd arukimaker
git lfs install --local
git lfs pull
git lfs ls-files
```

`git lfs pull` downloads the LFS data for the current checkout and puts the actual STL files in the working tree. In `git lfs ls-files`, an asterisk marks a file hydrated with its full content. Run `git lfs pull` from the repository root if an existing clone still contains pointer text.
