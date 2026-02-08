<?php
header("Content-Type: application/json");
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: POST, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type");

if ($_SERVER['REQUEST_METHOD'] == 'OPTIONS') {
    exit(0);
}

require_once 'database.php';

$response = ['status' => 'error', 'message' => 'Richiesta non valida.'];
$dbFile = 'inventory.db';

if ($_SERVER['REQUEST_METHOD'] == 'POST') {
    $json_data = file_get_contents('php://input');
    $data = json_decode($json_data, true);

    if (isset($data['it_artsortqd']) && is_array($data['it_artsortqd'])) {
        try {
            $database = new Database($dbFile);
            $database->createTable(); // Crea la tabella se non esiste
            $database->clearTable();  // Svuota la tabella

            $pdo = $database->getConnection();
            $stmt = $pdo->prepare(
                "INSERT INTO it_artsortqd (MAG, CODFOR, DESCRIZIONE_ARTNR, ARTNR, DESCRIZIONE_GRM, GRM, STATUS, SORTIM_CD, PICKING, COLLI_STOCK, MPL_COL, COL_STR, COL_PAL) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)"
            );

            $rowCount = 0;
            foreach ($data['it_artsortqd'] as $row) {
                $stmt->execute([
                    $row['MAG'] ?? null,
                    $row['CODFOR'] ?? null,
                    $row['DESCRIZIONE_ARTNR'] ?? null,
                    $row['ARTNR'] ?? null,
                    $row['DESCRIZIONE_GRM'] ?? null,
                    $row['GRM'] ?? null,
                    $row['STATUS'] ?? null,
                    $row['SORTIM_CD'] ?? null,
                    $row['PICKING'] ?? null,
                    $row['COLLI_STOCK'] ?? null,
                    $row['MPL_COL'] ?? null,
                    $row['COL_STR'] ?? null,
                    $row['COL_PAL'] ?? null,
                ]);
                $rowCount++;
            }

            $response['status'] = 'success';
            $response['message'] = "$rowCount righe inserite con successo nella tabella it_artsortqd.";
        } catch (Exception $e) {
            $response['message'] = 'Errore del server: ' . $e->getMessage();
            http_response_code(500);
        }
    } else {
        $response['message'] = 'Dati JSON non validi o mancanti.';
    }
}

echo json_encode($response);
?>