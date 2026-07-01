// Felei EmergencyNet - Portal Gateway Logic

document.addEventListener("DOMContentLoaded", () => {
    initOfflineMap();
    initLocalAIChat();
});

// --- Module 1: Leaflet Offline Mapping ---
let map;
function initOfflineMap() {
    // Default coordinate centers (Freetown, Sierra Leone)
    const FREETOWN_COORDS = [8.484, -13.229];
    
    // Initialize map container
    map = L.map('map').setView(FREETOWN_COORDS, 13);
    
    // Offline tile source pointing to nginx /tiles mount directory
    const offlineTileLayer = L.tileLayer('/tiles/{z}/{x}/{y}.png', {
        maxZoom: 18,
        minZoom: 10,
        attribution: 'Map data &copy; OpenStreetMap contributors (Offline)',
        errorTileUrl: 'data:image/svg+xml;utf8,<svg xmlns="http://www.w3.org/2000/svg" width="256" height="256" style="background:%230b0f17"><text x="50%25" y="50%25" fill="%234facfe" font-size="14" font-family="sans-serif" text-anchor="middle">Offline Tile (Uncached)</text></svg>'
    });
    
    offlineTileLayer.addTo(map);

    // Default markers for emergency services in Freetown
    const emergencyMarkers = [
        { name: "Connaught General Hospital", coords: [8.4891, -13.2384], type: "medical" },
        { name: "Ola During Children's Hospital", coords: [8.4862, -13.2185], type: "medical" },
        { name: "Emergency Response Center HQ", coords: [8.4795, -13.2255], type: "hq" }
    ];

    let markerGroup = L.layerGroup().addTo(map);

    // Apply markers on click
    document.getElementById("btn-markers").addEventListener("click", () => {
        markerGroup.clearLayers();
        emergencyMarkers.forEach(loc => {
            const popupText = `<b>${loc.name}</b><br/>Type: ${loc.type.toUpperCase()}<br/>Status: Functional`;
            L.marker(loc.coords).bindPopup(popupText).addTo(markerGroup);
        });
        map.setView(FREETOWN_COORDS, 13);
    });

    // Reset center on click
    document.getElementById("btn-freetown").addEventListener("click", () => {
        map.setView(FREETOWN_COORDS, 13);
    });
}

// --- Module 2: Local AI Assistant client (Ollama Connection) ---
function initLocalAIChat() {
    const chatInput = document.getElementById("chat-input");
    const sendBtn = document.getElementById("send-btn");
    const chatBox = document.getElementById("chat-box");
    
    // Target model preloaded on the server (Episode 6)
    const OLLAMA_MODEL = "qwen2.5:1.5b"; 

    // Handle user inputs
    function handleSend() {
        const query = chatInput.value.trim();
        if (!query) return;
        
        appendMessage("user", query);
        chatInput.value = "";
        
        // Setup AI reply container
        const assistantMessageElement = appendMessage("assistant", "Thinking...");
        
        // Submit to local Nginx API reverse-proxy endpoint
        fetch("/api/ollama/api/chat", {
            method: "POST",
            headers: {
                "Content-Type": "application/json"
            },
            body: JSON.stringify({
                model: OLLAMA_MODEL,
                messages: [
                    {
                        role: "system",
                        content: "You are Felei EmergencyNet, an offline AI assistant. You operate under critical conditions with no internet. Keep emergency guidance concise, structured, and factual. Give steps on medical first aid, basic engineering, mapping, and local logistics."
                    },
                    {
                        role: "user",
                        content: query
                    }
                ],
                stream: false
            })
        })
        .then(response => {
            if (!response.ok) {
                throw new Error("Local AI node returned network error.");
            }
            return response.json();
        })
        .then(data => {
            const reply = data.message.content || "Empty response from node.";
            assistantMessageElement.innerHTML = parseMarkdown(reply);
            scrollChatBottom();
        })
        .catch(err => {
            console.error(err);
            assistantMessageElement.innerHTML = `<span style="color:#ff5252">⚠️ Offline AI node unreachable. Verify Docker container status: 'docker logs felei_ollama'</span>`;
            scrollChatBottom();
        });
    }

    // Helper functions
    function appendMessage(sender, text) {
        const msgDiv = document.createElement("div");
        msgDiv.classList.add("message", sender);
        msgDiv.innerText = text;
        chatBox.appendChild(msgDiv);
        scrollChatBottom();
        return msgDiv;
    }

    function scrollChatBottom() {
        chatBox.scrollTop = chatBox.scrollHeight;
    }

    // Custom simple renderer for formatting AI bullets and bold strings without external libraries
    function parseMarkdown(text) {
        return text
            .replace(/\*\*(.*?)\*\*/g, '<strong>$1</strong>')
            .replace(/\*(.*?)\*/g, '<em>$1</em>')
            .replace(/`([^`]+)`/g, '<code>$1</code>')
            .replace(/\n/g, '<br/>');
    }

    // Bind event listeners
    sendBtn.addEventListener("click", handleSend);
    chatInput.addEventListener("keydown", (e) => {
        if (e.key === "Enter") handleSend();
    });
}
