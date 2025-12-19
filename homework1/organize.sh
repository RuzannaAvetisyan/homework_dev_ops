#!/bin/bash

if [ ! -f "./config.sh" ] || [ ! -f "./rules.sh" ]; then
	echo "Missing config.sh or rules.sh"
	exit 1
fi
source ./config.sh
source ./rules.sh

if [ "$DRY_RUN" -eq 1 ]; then
	echo "[dry-run] $IMG_DIR will be created"
  	echo "[dry-run] $DOC_DIR will be created"
  	echo "[dry-run] $SHELL_DIR will be created"
  	echo "[dry-run] $OTHER_DIR will be created"
else
  	mkdir -p "./$IMG_DIR" "./$DOC_DIR" "./$SHELL_DIR" "./$OTHER_DIR"
fi

declare -A SKIP_MAP
for file in "${EXCLUDE_NAMES[@]}"; do
    SKIP_MAP["$file"]=1
done

echoOrMove() {
	dir=$1
	shift
        local files=($@)
	if [[ ! -z ${files} ]]; then
		local renamedFiles=()
		local finalFiles=()
		for file in "${files[@]}"; do
			[[ ${SKIP_MAP["$file"]} ]] && continue
			if [[ "$TO_LOWERCASE" -eq 1 && "$file" == *[A-Z]* ]]; then
			  renamedFiles+=("${file}")
			  finalFiles+=("${file,,}")
      else
        finalFiles+=("$file")
      fi
    done
		if [ "$DRY_RUN" -eq 1 ]; then
			if [[ ! -z ${renamedFiles} ]]; then
				echo "[dry-run] ${renamedFiles[*]} files will be renamed to lowercase."
			fi
			echo "[dry-run] ${finalFiles[*]} files will be moved to ${dir} directory"
		else
			for file in "${renamedFiles[@]}"; do
				mv "$file" "${file,,}"
			done
			mv ${finalFiles[*]} "./$dir"
		fi
	fi
}

ignorFilePattern=()

iterateByType() {
	dir=$1
	shift
	file_exts=$@
	for fmt in ${file_exts[*]}; do
		if [ "$SKIP_HIDDEN" -eq 1 ]; then
			files=$(ls -m *.${fmt} 2>/dev/null | tr -s '\r\n' ' ')
		else
			files=$(ls -m -a *.${fmt} 2>/dev/null | tr -s '\r\n' ' ')
		fi
		echoOrMove "$dir" ${files[*]//,/}
		ignorFilePattern+=("-I" "*.${fmt}")
	done
}

iterateByType "$IMG_DIR" "${IMG_EXTS[@]}"
iterateByType "$DOC_DIR" "${DOC_EXTS[@]}"
iterateByType "$SHELL_DIR" "${SHELL_EXTS[@]}"

if [ "$SKIP_HIDDEN" -eq 1 ]; then
	otherFiles=$(ls -m "${ignorFilePattern[@]}" 2>/dev/null | tr -s '\r\n' ' ')
else
	otherFiles=$(ls -m -a "${ignorFilePattern[@]}" 2>/dev/null | tr -s '\r\n' ' ')
fi

otherFilteredFiles=()
for file in ${otherFiles[*]}; do
 	if [ -f "${file//,/}" ]; then
		otherFilteredFiles+="${file//,/} "
	fi
done

echoOrMove "$OTHER_DIR" "${otherFilteredFiles[@]}"