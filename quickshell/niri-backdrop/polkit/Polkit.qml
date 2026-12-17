// Polkit.qml
pragma ComponentBehavior: Bound

import Quickshell
import Quickshell.Services.Polkit
import QtQuick

Scope {
    id: polkit

    property PolkitAgent agent: PolkitAgent {
        onAuthenticationRequestStarted: promptLoader.active = true
    }

    Connections {
        target: polkit.agent.flow

        function onAuthenticationSucceeded(): void {
            Qt.callLater(() => {
                promptLoader.active = false;
            });
        }

        function onAuthenticationRequestCancelled(): void {
            Qt.callLater(() => {
                promptLoader.active = false;
            });
        }
    }

    LazyLoader {
        id: promptLoader
        loading: false

        component: PolkitPrompt {
            agent: polkit.agent
        }
    }
}
