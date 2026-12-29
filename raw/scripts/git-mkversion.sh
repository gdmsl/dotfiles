#!/usr/bin/env bash
# Cut a release: squash devel into <branch>, tag, push, and merge back into devel.

usage() {
    echo "Usage: $0 [-p remote] [-h] branch version"
    echo "  -p remote   Specify a remote repository to push to."
    echo "  -h          Display this help message."
    exit 1
}

remote=""

while getopts "p:h" opt; do
    case $opt in
    p)
        remote=$OPTARG
        ;;
    h)
        usage
        ;;
    \?)
        usage
        ;;
    esac
done

shift $((OPTIND - 1))

branch=$1
version=$2

if [ -z "$branch" ] || [ -z "$version" ]; then
    usage
fi

if ! git checkout "$branch"; then
    echo "Failed to checkout branch $branch"
    exit 1
fi

if ! git merge --squash devel; then
    echo "Failed to merge devel into $branch"
    echo "Opening interactive shell for resolution."
    echo "Remember to change version number."
    if ! "$SHELL"; then
        echo "Something went wrong with the interactive shell. Exiting."
        exit 1
    fi
else
    echo "Merge successful"
    echo "Opening interactive shell for changing version number."
    if ! "$SHELL"; then
        echo "Something went wrong with the interactive shell. Exiting."
        exit 1
    fi
fi

if ! git commit -am "chore(version): $version"; then
    echo "Failed to commit changes"
    exit 1
fi

if ! git tag "$version"; then
    echo "Failed to tag version $version"
    exit 1
fi

if ! git push; then
    echo "Failed to push changes"
    exit 1
fi

if ! git push --tags; then
    echo "Failed to push tags"
    exit 1
fi

if [ -n "$remote" ]; then
    if ! git push "$remote" "$branch"; then
        echo "Failed to push branch $branch to remote $remote"
        exit 1
    fi

    if ! git push "$remote" "$version"; then
        echo "Failed to push version $version to remote $remote"
        exit 1
    fi
fi

if ! git checkout devel; then
    echo "Failed to checkout branch devel"
    exit 1
fi

if ! git merge "$branch"; then
    echo "Merge conflict detected. Opening interactive shell for resolution."
    "$SHELL"
    echo "After resolving conflicts, continue the script manually:"
    echo "git commit -am 'Merge branch $branch into devel'"
    echo "git log --graph --oneline --all --decorate"
    exit 1
fi

git log --graph --oneline --all --decorate

echo "Version $version has been successfully created, pushed, and merged back into devel."
