<?php
class Database {
    private $pdo;

    public function __construct($filePath) {
        try {
            $this->pdo = new PDO('sqlite:' . $filePath);
            $this->pdo->setAttribute(PDO::ATTR_ERRMODE, PDO::ERRMODE_EXCEPTION);
        } catch (PDOException $e) {
            die("Errore di connessione al database: " . $e->getMessage());
        }
    }

    public function createTable() {
        // Struttura della tabella basata sul file IT_ARTSORTQD
        $this->pdo->exec("CREATE TABLE IF NOT EXISTS it_artsortqd (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            MAG TEXT,
            CODFOR TEXT,
            DESCRIZIONE_ARTNR TEXT, -- Prima colonna DESCRIZIONE
            ARTNR TEXT,
            DESCRIZIONE_GRM TEXT, -- Seconda colonna DESCRIZIONE
            GRM TEXT,
            STATUS TEXT,
            SORTIM_CD TEXT,
            PICKING TEXT,
            COLLI_STOCK TEXT,
            MPL_COL TEXT, -- Sostituito / con _
            COL_STR TEXT, -- Sostituito / con _
            COL_PAL TEXT, -- Sostituito / con _
            UPLOAD_DATE TIMESTAMP DEFAULT CURRENT_TIMESTAMP
        )");
    }

    // Svuota la tabella prima di un nuovo inserimento
    public function clearTable() {
        $this->pdo->exec("DELETE FROM it_artsortqd");
    }

    public function getConnection() {
        return $this->pdo;
    }
}
?>