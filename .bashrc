# ==================================
# RexSmartOS Bash Environment v0.1
# ==================================

# Load Rex Config

if [ -f "$HOME/.rexrc" ]; then
    source "$HOME/.rexrc"
fi


# Rex Command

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
            echo " Home    : $REX_HOME"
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


        help|"")
            
            echo "=============================="
            echo " RexSmartOS Commands"
            echo "=============================="
            echo ""
            echo "rex login  - Enter Rex Mode"
            echo "rex info   - Show Rex info"
            echo "rex help   - Show commands"
            echo ""

            ;;


        *)

            echo "Unknown command: $1"
            echo "Use: rex help"

            ;;

    esac

}


# Auto welcome

echo "[$REX_NAME v$REX_VERSION] Loaded"
echo "Type 'rex login' to enter Rex Mode"

