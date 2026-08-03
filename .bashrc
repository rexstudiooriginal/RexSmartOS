# ==================================
# RexSmartOS Bash Environment v0.1
# ==================================


# Load Rex Config

if [ -f "$HOME/.rexrc" ]; then
    source "$HOME/.rexrc"
fi



# Plugin Manager

rex-plugin() {

    case "$1" in

        list)

            echo "=============================="
            echo " RexSmartOS Plugin List"
            echo "=============================="
            echo ""

            if command -v curl >/dev/null 2>&1; then

                curl -s "$REX_REPO/index.json" | grep -E '"name"|"description"' | sed 's/[",]//g'

            else

                echo "curl belum tersedia"

            fi

            ;;


        install)

            if [ -z "$2" ]; then
                echo "Usage:"
                echo "rex plugin install <name>"
                return
            fi


            echo "Installing plugin: $2"

            if command -v curl >/dev/null 2>&1; then

                PLUGIN_DATA=$(curl -s "$REX_REPO/index.json")

                COMMAND=$(echo "$PLUGIN_DATA" | grep -A5 "\"$2\"" | grep command | cut -d'"' -f4)


                if [ ! -z "$COMMAND" ]; then

                    echo "Running:"
                    echo "$COMMAND"

                    eval "$COMMAND"

                else

                    echo "Plugin installer tidak ditemukan"

                fi

            fi

            ;;


        *)

            echo "Usage:"
            echo "rex plugin list"
            echo "rex plugin install <name>"

            ;;

    esac

}



# Main Rex Command

rex() {

    case "$1" in


        login)

            clear

            echo "================================"
            echo "        $REX_NAME"
            echo "================================"
            echo ""
            echo " Version : $REX_VERSION"
            echo " Mode    : Rex Shell"
            echo ""
            echo " RexSmartOS Active"
            echo "================================"

            ;;


        info)

            echo "=============================="
            echo "$REX_NAME"
            echo "Version : $REX_VERSION"
            echo "Repo    : $REX_REPO"
            echo "=============================="

            ;;



        plugin)

            rex-plugin "$2" "$3"

            ;;



        help|"")

            echo "=============================="
            echo " RexSmartOS Commands"
            echo "=============================="
            echo ""
            echo "rex login"
            echo "rex info"
            echo "rex plugin list"
            echo "rex plugin install <name>"
            echo "rex help"
            echo ""

            ;;



        *)

            echo "Unknown command:"
            echo "$1"
            echo "Use: rex help"

            ;;

    esac

}



echo "[$REX_NAME v$REX_VERSION] Loaded"
echo "Type 'rex login'"

