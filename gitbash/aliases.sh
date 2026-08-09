### git helper functions
# Returns the current branch name
function git_current_branch() {
  git branch --show-current 2> /dev/null
}

# Returns the main branch name (main, master, or trunk)
function git_main_branch() {
  command git rev-parse --git-dir &> /dev/null || return
  local ref
  for ref in refs/heads/{main,trunk,mainline,default,master} refs/remotes/origin/{main,trunk,mainline,default,master} refs/remotes/upstream/{main,trunk,mainline,default,master}; do
    if command git show-ref -q --verify $ref; then
      basename $ref
      return 0
    fi
  done

  # If no main branch found, default to 'main'
  echo main
  return 1
}

# Returns the development branch name (develop, development, dev, or devel)
function git_develop_branch() {
  command git rev-parse --git-dir &> /dev/null || return
  local ref
  for ref in refs/heads/{develop,development,dev,devel} refs/remotes/origin/{develop,development,dev,devel} refs/remotes/upstream/{develop,development,dev,devel}; do
    if command git show-ref -q --verify $ref; then
      basename $ref
      return 0
    fi
  done

  # If no develop branch found, default to 'develop'
  echo develop
  return 1
}

### local (private) configuration
# Branch names that shouldn't live in a public repo go in ~/.gitbash_local.sh
# See gitbash/local.sh.example for the template.
if [ -f "$HOME/.gitbash_local.sh" ]; then
  . "$HOME/.gitbash_local.sh"
fi

# Switches to the branch stored in the given environment variable
function git_switch_env() {
  local var_name="$1"
  local branch="${!var_name}"
  if [ -z "$branch" ]; then
    echo "$var_name is not set. Define it in ~/.gitbash_local.sh" >&2
    return 1
  fi
  git switch "$branch"
}

# Verifies the GitHub owner/repo used by the ghprc* aliases is configured
function gh_pr_target_check() {
  if [ -z "$GH_PR_OWNER" ] || [ -z "$GH_PR_REPO" ]; then
    echo "GH_PR_OWNER / GH_PR_REPO are not set. Define them in ~/.gitbash_local.sh" >&2
    return 1
  fi
}


### git autocomplete
if [ -f ~/.git-completion.bash ]; then
  . ~/.git-completion.bash
fi

# Some good standards, which are not used if the user
# creates his/her own .bashrc/.bash_profile

# --show-control-chars: help showing Korean or accented characters
alias ls='ls -F --color=auto --show-control-chars'
alias ll='ls -l'

case "$TERM" in
xterm*)
	# The following programs are known to require a Win32 Console
	# for interactive usage, therefore let's launch them through winpty
	# when run inside `mintty`.
	for name in node ipython php php5 psql python2.7 winget
	do
		case "$(type -p "$name".exe 2>/dev/null)" in
		''|/usr/bin/*) continue;;
		esac
		alias $name="winpty $name.exe"
	done
	;;
esac

alias af='alias | grep $1'
alias g=git
alias ga='git add'
alias gaa='git add --all'
alias gam='git am'
alias gama='git am --abort'
alias gamc='git am --continue'
alias gams='git am --skip'
alias gamscp='git am --show-current-patch'
alias gap='git apply'
alias gapa='git add --patch'
alias gapt='git apply --3way'
alias gau='git add --update'
alias gav='git add --verbose'
alias gb='git branch'
alias gbD='git branch --delete --force'
alias gba='git branch --all'
alias gbd='git branch --delete'
alias gbda='git branch --no-color --merged | command grep -vE "^([+*]|\s*($(git_main_branch)|$(git_develop_branch))\s*$)" | command xargs git branch --delete 2>/dev/null'
alias gbg='git branch -vv | grep ": gone\]"'
alias gbgD='git branch --no-color -vv | grep ": gone\]" | awk '\''{print $1}'\'' | xargs git branch -D'
alias gbgd='git branch --no-color -vv | grep ": gone\]" | awk '\''{print $1}'\'' | xargs git branch -d'
alias gbl='git blame -b -w'
alias gbnm='git branch --no-merged'
alias gbr='git branch | cat'
alias gbrf='git branch | cat | grep $1'
alias gbs='git bisect'
alias gbsb='git bisect bad'
alias gbsg='git bisect good'
alias gbsr='git bisect reset'
alias gbss='git bisect start'
alias gc='git commit --verbose'
alias gca='git commit --verbose --all'
alias gcam='git commit --all --message'
alias gcas='git commit --all --signoff'
alias gcasm='git commit --all --signoff --message'
alias gcb='git checkout -b'
alias gcd='git checkout $(git_develop_branch)'
alias gcf='git config --list'
alias gcl='git clone --recurse-submodules'
alias gclean='git clean --interactive -d'
alias gcm='git checkout $(git_main_branch)'
alias gcmsg='git commit --message'
alias gco='git checkout'
alias gcor='git checkout --recurse-submodules'
alias gcount='git shortlog --summary --numbered'
alias gcp='git cherry-pick'
alias gcpa='git cherry-pick --abort'
alias gcpc='git cherry-pick --continue'
alias gcs='git commit --gpg-sign'
alias gcsm='git commit --signoff --message'
alias gcss='git commit --gpg-sign --signoff'
alias gcssm='git commit --gpg-sign --signoff --message'
alias gd='git diff'
alias gdca='git diff --cached'
alias gdct='git describe --tags $(git rev-list --tags --max-count=1)'
alias gdcw='git diff --cached --word-diff'
alias gds='git diff --staged'
alias gdt='git diff-tree --no-commit-id --name-only -r'
alias gdup='git diff @{upstream}'
alias gdw='git diff --word-diff'
alias gf='git fetch'
alias gfa='git fetch --all --prune --jobs=10'
alias gfg='git ls-files | grep'
alias gfo='git fetch origin'
alias gg='git gui citool'
alias gga='git gui citool --amend'
alias gl='git pull'
alias ggpull='git pull origin "$(git_current_branch)"'
alias ggpur=ggu
alias ggpush='git push origin "$(git_current_branch)"'
alias ggsup='git branch --set-upstream-to=origin/$(git_current_branch)'
alias ghh='git help'
alias gignm='echo ".DS_Store\nnode_modules\n.env\ncoverage" > .gitignore'
alias gignore='git update-index --assume-unchanged'
alias gk='\gitk --all --branches &!'
alias gke='\gitk --all $(git log --walk-reflogs --pretty=%h) &!'gl='git pull'
alias glg='git log --stat'
alias glgg='git log --graph'
alias glgga='git log --graph --decorate --all'
alias glgm='git log --graph --max-count=10'
alias glgp='git log --stat --patch'
alias glo='git log --oneline --decorate'
alias globurl='noglob urlglobber '
alias glod='git log --graph --pretty='\''%Cred%h%Creset -%C(auto)%d%Creset %s %Cgreen(%ad) %C(bold blue)<%an>%Creset'\'
alias glods='git log --graph --pretty='\''%Cred%h%Creset -%C(auto)%d%Creset %s %Cgreen(%ad) %C(bold blue)<%an>%Creset'\'' --date=short'
alias glog='git log --oneline --decorate --graph'
alias gloga='git log --oneline --decorate --graph --all'
alias glol='git log --graph --pretty='\''%Cred%h%Creset -%C(auto)%d%Creset %s %Cgreen(%ar) %C(bold blue)<%an>%Creset'\'
alias glola='git log --graph --pretty='\''%Cred%h%Creset -%C(auto)%d%Creset %s %Cgreen(%ar) %C(bold blue)<%an>%Creset'\'' --all'
alias glols='git log --graph --pretty='\''%Cred%h%Creset -%C(auto)%d%Creset %s %Cgreen(%ar) %C(bold blue)<%an>%Creset'\'' --stat'
alias glp=_git_log_prettily
alias gluc='git pull upstream $(git_current_branch)'
alias glum='git pull upstream $(git_main_branch)'
alias gm='git merge'
alias gma='git merge --abort'
alias gmom='git merge origin/$(git_main_branch)'
alias gms='git merge --squash'
alias gmtl='git mergetool --no-prompt'
alias gmtlvim='git mergetool --no-prompt --tool=vimdiff'
alias gmum='git merge upstream/$(git_main_branch)'
alias gp='git push'
alias gpd='git push --dry-run'
alias gpf='git push --force-with-lease --force-if-includes'
alias gpoat='git push origin --all && git push origin --tags'
alias gpod='git push origin --delete'
alias gpr='git pull --rebase'
alias gpristine='git reset --hard && git clean --force -dfx'
alias gpsup='git push --set-upstream origin $(git_current_branch)'
alias gpsupf='git push --set-upstream origin $(git_current_branch) --force-with-lease --force-if-includes'
alias gpu='git push upstream'
alias gpv='git push --verbose'
alias gr='git remote'
alias gra='git remote add'
alias grb='git rebase'
alias grba='git rebase --abort'
alias grbc='git rebase --continue'
alias grbd='git rebase $(git_develop_branch)'
alias grbi='git rebase --interactive'
alias grbm='git rebase $(git_main_branch)'
alias grbo='git rebase --onto'
alias grbom='git rebase origin/$(git_main_branch)'
alias grbs='git rebase --skip'
alias grep='grep --color=auto --exclude-dir={.bzr,CVS,.git,.hg,.svn,.idea,.tox}'
alias grev='git revert'
alias grh='git reset'
alias grhh='git reset --hard'
alias grm='git rm'
alias grmc='git rm --cached'
alias grmv='git remote rename'
alias groh='git reset origin/$(git_current_branch) --hard'
alias grrm='git remote remove'
alias grs='git restore'
alias grset='git remote set-url'
alias grss='git restore --source'
alias grst='git restore --staged'
alias grt='cd "$(git rev-parse --show-toplevel || echo .)"'
alias gru='git reset --'
alias grup='git remote update'
alias grv='git remote --verbose'
alias gsb='git status --short --branch'
alias gsd='git svn dcommit'
alias gsh='git show'
alias gsi='git submodule init'
alias gsps='git show --pretty=short --show-signature'
alias gsr='git svn rebase'
alias gss='git status --short'
alias gst='git status'
alias gsta='git stash push'
alias gstaa='git stash apply'
alias gstall='git stash --all'
alias gstc='git stash clear'
alias gstd='git stash drop'
alias gstl='git stash list'
alias gstp='git stash pop'
alias gsts='git stash show --text'
alias gstu='gsta --include-untracked'
alias gsu='git submodule update'
alias gsw='git switch'
alias gswc='git switch --create'
alias gswd='git switch $(git_develop_branch)'
alias gswm='git switch $(git_main_branch)'
alias gswx='git_switch_env GIT_BRANCH_X'
alias gswy='git_switch_env GIT_BRANCH_Y'
alias gswz='git_switch_env GIT_BRANCH_Z'
alias gtl='gtl(){ git tag --sort=-v:refname -n --list "${1}*" }; noglob gtl'
alias gts='git tag --sign'
alias gtv='git tag | sort -V'
alias gubf='gulp build --feature $1'
alias gunignore='git update-index --no-assume-unchanged'
alias gunwip='git rev-list --max-count=1 --format="%s" HEAD | grep -q "\--wip--" && git reset HEAD~1'
alias gup='git pull --rebase'
alias gupa='git pull --rebase --autostash'
alias gupav='git pull --rebase --autostash --verbose'
alias gupom='git pull --rebase origin $(git_main_branch)'
alias gupomi='git pull --rebase=interactive origin $(git_main_branch)'
alias gupv='git pull --rebase --verbose'
alias guw='gulp watch-dev-files'
alias gwch='git whatchanged -p --abbrev-commit --pretty=medium'
alias gwip='git add -A; git rm $(git ls-files --deleted) 2> /dev/null; git commit --no-verify --no-gpg-sign --message "--wip-- [skip ci]"'
alias gwt='git worktree'
alias gwta='git worktree add'
alias gwtls='git worktree list'
alias gwtmv='git worktree move'
alias gwtrm='git worktree remove'



# GitHub PR comments viewer
alias ghprc='ghprc() { 
  if [ -z "$1" ]; then 
    echo "Usage: ghprc <PR_NUMBER>";
    return 1;
  fi;
  gh_pr_target_check || return 1;
  gh api graphql -f query="
query {
  repository(owner: \"$GH_PR_OWNER\", name: \"$GH_PR_REPO\") {
    pullRequest(number: $1) {
      title
      state
      reviewThreads(first: 100) {
        nodes {
          isResolved
          comments(first: 10) {
            nodes {
              body
              author { login }
              path
              line
              createdAt
            }
          }
        }
      }
    }
  }
}" --jq ".data.repository.pullRequest | 
  \"Title: \\(.title)\\n\" +
  \"State: \\(.state)\\n\" +
  \"\\n--- Review Threads ---\\n\" +
  (.reviewThreads.nodes | to_entries[] | 
    \"\\n[Thread #\\(.key + 1)] \\(if .value.isResolved then \"✓ RESOLVED\" else \"⚠ UNRESOLVED\" end)\\n\" +
    (.value.comments.nodes[] | 
      \"  ��� @\\(.author.login) (\\(.createdAt))\\n\" +
      \"  File: \\(.path // \"N/A\") \\(if .line then \"Line: \\(.line)\" else \"\" end)\\n\" +
      \"  \\(.body)\\n\" +
      \"  \\(\"─\" * 60)\\n\"
    )
  )"; 
}; ghprc'

# GitHub PR unresolved comments only
alias ghprcu='ghprcu() { 
  if [ -z "$1" ]; then 
    echo "Usage: ghprcu <PR_NUMBER>";
    return 1;
  fi;
  gh_pr_target_check || return 1;
  gh api graphql -f query="
query {
  repository(owner: \"$GH_PR_OWNER\", name: \"$GH_PR_REPO\") {
    pullRequest(number: $1) {
      title
      state
      reviewThreads(first: 100) {
        nodes {
          isResolved
          comments(first: 10) {
            nodes {
              body
              author { login }
              path
              line
              createdAt
            }
          }
        }
      }
    }
  }
}" --jq ".data.repository.pullRequest | 
  \"Title: \\(.title)\\n\" +
  \"State: \\(.state)\\n\" +
  \"\\n⚠ UNRESOLVED THREADS\\n\" +
  ([.reviewThreads.nodes[] | select(.isResolved == false)] | 
    if length == 0 then \"\\n✓ No unresolved threads!\\n\" 
    else to_entries[] | 
      \"\\n[Thread #\\(.key + 1)]\\n\" +
      (.value.comments.nodes[] | 
        \"  ��� @\\(.author.login) (\\(.createdAt))\\n\" +
        \"  File: \\(.path // \"N/A\") \\(if .line then \"Line: \\(.line)\" else \"\" end)\\n\" +
        \"  \\(.body)\\n\" +
        \"  \\(\"─\" * 60)\\n\"
      )
    end
  )"; 
}; ghprcu'

# GitHub PR resolved comments only
alias ghprcr='ghprcr() { 
  if [ -z "$1" ]; then 
    echo "Usage: ghprcr <PR_NUMBER>";
    return 1;
  fi;
  gh_pr_target_check || return 1;
  gh api graphql -f query="
query {
  repository(owner: \"$GH_PR_OWNER\", name: \"$GH_PR_REPO\") {
    pullRequest(number: $1) {
      title
      state
      reviewThreads(first: 100) {
        nodes {
          isResolved
          comments(first: 10) {
            nodes {
              body
              author { login }
              path
              line
              createdAt
            }
          }
        }
      }
    }
  }
}" --jq ".data.repository.pullRequest | 
  \"Title: \\(.title)\\n\" +
  \"State: \\(.state)\\n\" +
  \"\\n✓ RESOLVED THREADS\\n\" +
  ([.reviewThreads.nodes[] | select(.isResolved == true)] | 
    if length == 0 then \"\\n⚠ No resolved threads yet.\\n\" 
    else to_entries[] | 
      \"\\n[Thread #\\(.key + 1)]\\n\" +
      (.value.comments.nodes[] | 
        \"  ��� @\\(.author.login) (\\(.createdAt))\\n\" +
        \"  File: \\(.path // \"N/A\") \\(if .line then \"Line: \\(.line)\" else \"\" end)\\n\" +
        \"  \\(.body)\\n\" +
        \"  \\(\"─\" * 60)\\n\"
      )
    end
  )"; 
}; ghprcr'

# GitHub PR unresolved comments for current branch (auto-detects PR number)
alias ghprcu-auto='PR_NUM=$(gh pr list --head $(git branch --show-current) --json number --jq ".[0].number" 2>/dev/null); if [ -n "$PR_NUM" ]; then ghprcu "$PR_NUM"; else echo "No PR found for current branch"; fi'
