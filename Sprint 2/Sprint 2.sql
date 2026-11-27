   
   -- Creamos la base de datos
    CREATE DATABASE IF NOT EXISTS transactions;
    USE transactions;

    -- Creamos la tabla company
    CREATE TABLE IF NOT EXISTS company (
        id VARCHAR(15) PRIMARY KEY,
        company_name VARCHAR(255),
        phone VARCHAR(15),
        email VARCHAR(100),
        country VARCHAR(100),
        website VARCHAR(255)
    );
    
DESCRIBE company;

    -- Creamos la tabla transaction
    CREATE TABLE IF NOT EXISTS transaction (
    id VARCHAR(255) PRIMARY KEY,
    credit_card_id VARCHAR(15) REFERENCES credit_card (id),
    company_id VARCHAR(20),
    user_id INT REFERENCES user (id),
    lat FLOAT,
    longitude FLOAT,
    timestamp TIMESTAMP,
    amount DECIMAL(10 , 2 ),
    declined BOOLEAN,
    FOREIGN KEY (company_id)
        REFERENCES company (id)
);

DESCRIBE transaction;

-- Nivel 1. Exercicio 2
-- Llistat dels països que estan generant vendes.
USE transactions;
SELECT DISTINCT
    country
FROM
    company
        JOIN
    transaction ON transaction.company_id = company.id
WHERE
    declined = 0;

-- Des de quants països es generen les vendes.
SELECT 
    COUNT(DISTINCT country) AS Numero_paises
FROM
    company
        JOIN
    transaction ON transaction.company_id = company.id
WHERE
    declined = 0;


-- Identifica la companyia amb la mitjana més gran de vendes.

SELECT 
    company_name, ROUND(AVG(amount), 2) AS media_ventas
FROM
    company
        JOIN
    transaction ON transaction.company_id = company.id
WHERE
    declined = 0
GROUP BY company_id , company_name
ORDER BY media_ventas DESC
LIMIT 1;

-- Exercici 3: Utilitzant només subconsultes (sense utilitzar JOIN):
-- Mostra totes les transaccions realitzades per empreses d'Alemanya.

SELECT 
    *
FROM
    transaction
WHERE
    EXISTS( SELECT 
            id
        FROM
            company
        WHERE
            transaction.company_id = company.id
                AND country = 'Germany');
       
-- Llista les empreses que han realitzat transaccions per un amount superior a la mitjana de totes les transaccions.

SELECT 
    company_name
FROM
    company
WHERE
    EXISTS( SELECT 
            company_id
        FROM
            transaction
        WHERE
            amount > (SELECT 
                    ROUND(AVG(amount), 2)
                FROM
                    transaction)
                AND company.id = transaction.company_id)
ORDER BY company.company_name;
                            
                            
-- Eliminaran del sistema les empreses que no tenen transaccions registrades, entrega el llistat 
-- d'aquestes empreses.

SELECT 
    id, company_name
FROM
    company
WHERE
    NOT EXISTS( SELECT 
            1
        FROM
            transaction
        WHERE
            company.id = transaction.company_id);
                
/* Exercici 4
La teva tasca és dissenyar i crear una taula anomenada "credit_card" que emmagatzemi detalls crucials sobre
 les targetes de crèdit. La nova taula ha de ser capaç d'identificar de manera única cada targeta i establir 
 una relació adequada amb les altres dues taules ("transaction" i "company"). Després de crear la taula serà 
 necessari que ingressis la informació del document denominat "dades_introduir_credit". Recorda mostrar el 
 diagrama i realitzar una breu descripció d'aquest.
-- id, iban, pan, pin, cvv, expiring_date*/

USE transactions;
CREATE TABLE credit_card (id VARCHAR(15) PRIMARY KEY,
									iban VARCHAR(34),
                                    pan VARCHAR(25),
                                    pin VARCHAR(4),
                                    cvv VARCHAR(4),
                                    expiring_date VARCHAR(10));
                                    
                                    
DESCRIBE credit_card;


UPDATE credit_card 
SET 
    expiring_date = STR_TO_DATE(expiring_date, '%m/%d/%y')
WHERE
    id > '';
    
ALTER TABLE credit_card
MODIFY COLUMN expiring_date DATE;

DESCRIBE credit_card;


ALTER TABLE transaction 
ADD CONSTRAINT fk_transaction_credit_card
FOREIGN KEY (credit_card_id) REFERENCES credit_card(id);

DESCRIBE transaction;


/*Exercici 5
El departament de Recursos Humans ha identificat un error en el número de compte associat a la targeta de
 crèdit amb ID CcU-2938. La informació que ha de mostrar-se per a aquest 
 registre és: TR323456312213576817699999. Recorda mostrar que el canvi es va realitzar.*/
 
 
SELECT 
    *
FROM
    credit_card
WHERE
    id = "CcU-2938";



UPDATE credit_card 
SET 
    iban = 'TR323456312213576817699999'
WHERE
    id = 'CcU-2938';



SELECT 
    *
FROM
    credit_card
WHERE
    id = 'CcU-2938';
    


-- Exercici 6: En la taula "transaction" ingressa una nova transacció amb la següent informació:
-- Id 108B1D1D-5B23-A76C-55EF-C568E49A99DD , credit_card_id CcU-9999 , company_id    b-9999 
-- user_id   9999,   lat  829.999,   longitude   117.999 , amount  111.11 ,declined  0 

USE transactions;


SELECT 
    id
FROM
    company
WHERE
    id = "b-9999";

SELECT 
    id
FROM
    credit_card
WHERE
    id = "CcU-9999";
   
   


INSERT INTO company (id)
VALUE("b-9999");



SELECT 
    id
FROM
    company
WHERE
    id ="b-9999";
    
    
    
INSERT INTO credit_card (id)
VALUE("CcU-9999");

SELECT 
    id
FROM
    credit_card
WHERE
    id = "CcU-9999";

INSERT INTO transaction (Id,credit_card_id,company_id,user_id,lat,longitude,amount,declined)
VALUES("108B1D1D-5B23-A76C-55EF-C568E49A99DD","CcU-9999","b-9999", 9999,829.999,117.999,111.11,0);

SELECT 
    *
FROM
    transaction
WHERE
    id = '108B1D1D-5B23-A76C-55EF-C568E49A99DD';


-- Exercici 7: Des de recursos humans et sol·liciten eliminar la columna "pan" de la taula credit_card. Recorda mostrar el canvi 
-- realitzat.


DESCRIBE credit_card;


ALTER TABLE credit_card
DROP COLUMN pan;


DESCRIBE credit_card;


/*Exercici 8: Descarrega els arxius CSV que trobaràs a l'apartat de recursos:
american_users.csv   european_users.csv  companies.csv   credit_cards.csv     transactions.csv
Estudia'ls i dissenya una base de dades amb un esquema d'estrella que contingui, almenys 4 taules de les quals puguis realitzar
les següents consultes: La taula de products.csv l'utilitzarem més endavant. */


CREATE DATABASE sales;
USE sales;


CREATE TABLE users (
    id INT PRIMARY KEY,
    name VARCHAR(50),
    surname VARCHAR(150),
    phone VARCHAR(30),
    email VARCHAR(50),
    birth_date VARCHAR(20),
    country VARCHAR(100),
    city VARCHAR(100),
    postal_code VARCHAR(30),
    address VARCHAR(100),
    signup_date DATE,
    user_segment VARCHAR(150),
    income_band ENUM('low', 'medium', 'high', 'very_high'),
    region VARCHAR(50)
);

DESCRIBE users;


CREATE TABLE credit_cards (
    id VARCHAR(50) PRIMARY KEY,
    user_id INT,
    iban VARCHAR(50),
    pan VARCHAR(50),
    pin VARCHAR(10),
    cvv VARCHAR(10),
    track1 VARCHAR(200),
    track2 VARCHAR(200),
    expiring_date VARCHAR(20),
    card_type ENUM('credit', 'premium_credit', 'debit', 'prepaid'),
    card_renewal_flag TINYINT(1)
);

DESCRIBE credit_cards;

CREATE TABLE companies (
    id VARCHAR(200) PRIMARY KEY,
    company_name VARCHAR(200),
    phone VARCHAR(30),
    email VARCHAR(100),
    country VARCHAR(100),
    website VARCHAR(200),
    merchant_category VARCHAR(50),
    merchant_price_position ENUM('mid-market', 'budget', 'premium')
);


DESCRIBE companies;

CREATE TABLE transactions (id VARCHAR(100) PRIMARY KEY,
card_id VARCHAR(50),
company_id VARCHAR(200),
timestamp TIMESTAMP,
amount DECIMAL(10,2),
declined TINYINT(1),
product_ids	VARCHAR(100),
user_id	INT,
lat	VARCHAR(200),
longitude VARCHAR(200),
discount_amount DECIMAL(10,2),
tax_amount DECIMAL(10,2),
shipping_amount DECIMAL(10,2),	
channel	ENUM("store","marketplace","online"),
campaign_id VARCHAR(100),
device_type	 ENUM("pos","mobile","desktop","tablet"),
is_international TINYINT(1),
decline_reason VARCHAR(150),	
distance_km DECIMAL(10,2),
CONSTRAINT fk_users
FOREIGN KEY (user_id) REFERENCES users(id),
CONSTRAINT fk_credit_cards
FOREIGN KEY (card_id) REFERENCES credit_cards(id),
CONSTRAINT fk_companies
FOREIGN KEY (company_id) REFERENCES companies(id)
);


DESCRIBE transactions;


LOAD DATA LOCAL INFILE "C:/Users/star/Downloads/N1-Ex.8__american_users.csv"
INTO TABLE users
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ","
OPTIONALLY ENCLOSED BY  '"'
LINES TERMINATED BY "\n"
IGNORE 1 ROWS
(id, name, surname, phone, email, birth_date, country, city, postal_code, address, signup_date, user_segment, income_band);

UPDATE users 
SET 
    region = 'America'
WHERE
    region IS NULL AND id > 0;
    
    
LOAD DATA LOCAL INFILE "C:/Users/star/Downloads/N1-Ex.8__european_users.csv"
INTO TABLE users
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ","
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY "\n"
IGNORE 1 ROWS
(id, name, surname, phone, email, birth_date, country, city, postal_code, address, signup_date, user_segment, income_band);


UPDATE users 
SET 
    region = 'Europe'
WHERE
    region IS NULL AND id > 0;
 
 

UPDATE users 
SET 
    birth_date = STR_TO_DATE(birth_date, '%b %e, %Y')
WHERE
    id > 0;


ALTER TABLE users 
MODIFY COLUMN birth_date DATE;


DESCRIBE users;


SELECT 
    birth_date, country, region
FROM
    users
WHERE
    region = "America";
    
    
SELECT 
    birth_date, country, region
FROM
    users
WHERE
    region = "Europe";
    

LOAD DATA LOCAL INFILE "C:/Users/star/Downloads/N1-Ex.8__credit_cards.csv"
INTO TABLE credit_cards
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ","
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY "\n"
IGNORE 1 ROWS
(id,user_id,iban,pan,pin,cvv,track1,track2,expiring_date,card_type,card_renewal_flag);


UPDATE credit_cards 
SET 
    expiring_date = STR_TO_DATE(expiring_date, '%m/%d/%y')
WHERE
    id > '';
    

ALTER TABLE credit_cards
MODIFY COLUMN expiring_date DATE;


DESCRIBE credit_cards;


LOAD DATA LOCAL INFILE "C:/Users/star/Downloads/N1-Ex.8__companies.csv"
INTO TABLE companies
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ","
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY "\n"
IGNORE 1 ROWS
(id,company_name,phone,email,country,website,merchant_category,merchant_price_position);


LOAD DATA LOCAL INFILE "C:/Users/star/Downloads/N1-Ex.8__transactions.csv"
INTO TABLE transactions
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ";"
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY "\n"
IGNORE 1 ROWS
(id,card_id,company_id,timestamp,amount,declined,product_ids,user_id,lat,longitude,discount_amount,tax_amount,shipping_amount,channel,
campaign_id,device_type,is_international,decline_reason,distance_km);


--  Exercici 9: Realitza una subconsulta que mostri tots els usuaris amb més de 80 transaccions utilitzant almenys 2 taules.

SELECT 
    *
FROM
    users u
WHERE
    EXISTS( SELECT 
            user_id
        FROM
            transactions t
        WHERE
            u.id = t.user_id
        GROUP BY user_id
        HAVING COUNT(id) > 80)
ORDER BY TRIM(u.name) ASC;
    


--  Exercici 10: Mostra la mitjana d'amount per IBAN de les targetes de crèdit a la companyia Donec Ltd, utilitza almenys 2 taules


SELECT 
    cc.iban,
    ROUND(AVG(t.amount), 2) AS media_transacciones
FROM
    transactions t
        LEFT JOIN
    companies co ON co.id = t.company_id
        LEFT JOIN
    credit_cards cc ON cc.id = t.card_id
WHERE
    co.company_name = "Donec Ltd"
GROUP BY cc.iban
ORDER BY media_transacciones DESC;


/* Nivell 2: Exercici 1
Identifica els cinc dies que es va generar la quantitat més gran d'ingressos a l'empresa per vendes. Mostra la data de cada transacció juntament amb el total de les vendes.
5 dias con cantidad mas grande ingresos ( top 5 MAX ingresos x dia)
 Mostrar: timestamp ( cambiar a datE PARA PODER HACER EL EJERCICIO, AMOUNT) Y TOTAL VENTAL */
 

SELECT 
    DATE(timestamp) AS Fecha, SUM(amount) AS Total_ventas
FROM
    transactions t
WHERE
    declined = 0
GROUP BY DATE(timestamp)
ORDER BY Total_ventas DESC
LIMIT 5;

					
 /*Exercici 2: Presenta el nom, telèfon, país, data i amount, d'aquelles empreses que van realitzar transaccions amb un valor
 comprès entre 350 i 400 euros i en alguna d'aquestes dates: 29 d'abril del 2015, 20 de juliol del 2018 i 13 de març del 2024.
 Ordena els resultats de major a menor quantitat.    
 Mostrar: nombre, tlf, pais, fecha y amount de empresas con transacciones BETWEEN 350 y 400 euros y 
 date IN (2015/04/29, 2018/07/20 , 2024/03/13)
 ordenar resultados DESC*/
 
SELECT 
    c.company_name,
    c.phone,
    c.country,
    DATE(t.timestamp) AS date,
    t.amount
FROM
    transactions t
        JOIN
    companies c ON c.id = t.company_id
WHERE
    (t.amount BETWEEN 350 AND 400)
        AND (DATE(t.timestamp) IN ('2015/04/29' , '2018/07/20', '2024/03/13'))
ORDER BY t.amount DESC;

 
 /*Exercici 3
Necessitem optimitzar l'assignació dels recursos i dependrà de la capacitat operativa que es requereixi, per la qual cosa et demanen
la informació sobre la quantitat de transaccions que realitzen les empreses, però el departament de recursos humans és exigent i vol 
un llistat de les empreses on especifiquis si tenen igual o més de 400 transaccions o menys.
Q de transacciones x empresa y empresas con Q transacciones >= 400*/


SELECT 
    c.company_name,
    c.id,
    COUNT(t.id) AS Q_transacciones,
    CASE
        WHEN COUNT(t.id) < 400 THEN 'Menos de 400'
        ELSE 'Mas de 400'
    END AS clasificación
FROM
    transactions t
        JOIN
    companies c ON c.id = t.company_id
GROUP BY c.id , c.company_name
ORDER BY Q_transacciones DESC;


-- Ejercicio 4:Elimina de la tabla transacción el registro con ID 000447FE-B650-4DCF-85DE-C7ED0EE1CAAD de la base de datos

SELECT 
    *
FROM
    transactions
WHERE
    id = '000447FE-B650-4DCF-85DE-C7ED0EE1CAAD';
    

DELETE FROM transactions 
WHERE
    id = '000447FE-B650-4DCF-85DE-C7ED0EE1CAAD';
    

SELECT 
    *
FROM
    transactions
WHERE
    id = '000447FE-B650-4DCF-85DE-C7ED0EE1CAAD';
    

/* Ejercicio 5
La sección de marketing desea tener acceso a información específica para realizar análisis y estrategias efectivas. Se ha solicitado crear
una vista que proporcione detalles clave sobre las compañías y sus transacciones. Será necesaria que crees una vista llamada VistaMarketing
que contenga la siguiente información: Nombre de la compañía. Teléfono de contacto. País de residencia. Media de compra realizado por cada compañía.
Presenta la vista creada, ordenando los datos de mayor a menor promedio de compra.
Crear Vista:  VistaMarketing. Info: company_name, phone, country, AVG(amout) by company order by desc*/

CREATE VIEW VistaMarketing AS
    SELECT 
        c.id,
        c.company_name,
        c.phone,
        c.country,
        ROUND(AVG(t.amount), 2) AS media_compra
    FROM
        transactions t
            JOIN
        companies c ON c.id = t.company_id
    WHERE
        declined = 0
    GROUP BY c.id , c.company_name , c.phone , c.country
    ORDER BY media_compra DESC;
    
    

SELECT 
    *
FROM
    VistaMarketing
;

/*Nivell 3
Exercici 1: Crea una nova taula que reflecteixi l'estat de les targetes de crèdit basat en si les tres últimes transaccions
 han estat declinades aleshores és inactiu, si almenys una no és rebutjada aleshores és actiu. Partint d’aquesta taula respon:
Quantes targetes estan actives?*/


CREATE TABLE IF NOT EXISTS credit_cards_status  AS
SELECT card_id,
CASE WHEN SUM(declined)=3 THEN "Inactive"
ELSE "Active" END AS card_status
FROM (SELECT card_id, declined, 
		ROW_NUMBER() OVER(PARTITION BY card_id ORDER BY timestamp DESC) AS orden
		FROM transactions) AS recent_transactions
        WHERE orden<=3
        GROUP BY card_id;
        
        
SELECT 
    *
FROM
    credit_cards_status;
    
    
        
ALTER TABLE credit_cards_status
    ADD PRIMARY KEY (card_id),
    ADD CONSTRAINT fk_credit_cards_ccs
        FOREIGN KEY (card_id) REFERENCES credit_cards(id);
        
        
DESCRIBE credit_cards_status;


SELECT 
    COUNT(*) AS Active_cards
FROM
    credit_cards_status
WHERE
  card_status = "Active";
  

/*Exercici 2
Crea una taula amb la qual puguem unir les dades de l'arxiu de products.csv amb la base de dades creada 
(ja que fins ara no podíem fer-ho), tenint en compte que des de transaction tens product_ids. Genera la següent
 consulta: Necessitem conèixer el nombre de vegades que s'ha venut cada producte.*/

CREATE TABLE IF NOT EXISTS products (
    id INT NOT NULL AUTO_INCREMENT PRIMARY KEY,
    product_name VARCHAR(100),
    price VARCHAR(25),
    price_currency VARCHAR(10) DEFAULT 'USD',
    colour VARCHAR(25),
    weight DECIMAL(10 , 2 ),
    warehouse_id VARCHAR(25),
    category VARCHAR(50),
    brand VARCHAR(100),
    cost VARCHAR(25),
    cost_currency VARCHAR(10) DEFAULT 'USD',
    launch_date DATE
);


DESCRIBE products;


                    
CREATE TABLE IF NOT EXISTS products_transactions (
    id INT AUTO_INCREMENT PRIMARY KEY,
    product_id INT,
    transaction_id VARCHAR(100),
    CONSTRAINT fk_transactions FOREIGN KEY (transaction_id)
        REFERENCES transactions (id),
    CONSTRAINT fk_products FOREIGN KEY (product_id)
        REFERENCES products (id)
);


DESCRIBE products_transactions;



LOAD DATA LOCAL INFILE "C:/Users/star/Downloads/N1-Ex.8__products.csv"
INTO TABLE products
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ","
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY "\n"
IGNORE 1 ROWS
(id,product_name,price,colour,weight,warehouse_id,category,brand,cost,launch_date);


SELECT *
FROM products;



UPDATE products 
SET 
    price = REPLACE(price, '$', ''),
    cost = REPLACE(cost, '$', '')
WHERE
    id > 0;
    
    
SELECT price,cost
FROM products;



ALTER TABLE products
MODIFY COLUMN price DECIMAL(10, 2),
MODIFY COLUMN cost DECIMAL(10, 2)
;

DESCRIBE products;



INSERT INTO products_transactions (transaction_id, product_id)
SELECT 
    t.id,
    CAST(TRIM(jt.product_id) AS UNSIGNED)
FROM transactions t
JOIN JSON_TABLE(
    CONCAT('["', REPLACE(t.product_ids, ',', '","'), '"]'),
    '$[*]' COLUMNS (product_id VARCHAR(20) PATH '$')
) jt;


SELECT *
FROM products_transactions;



SELECT 
    p.id, p.product_name, COUNT(t.id) AS NumbTimes_sold
FROM
    transactions t
        JOIN
    products_transactions pt ON t.id = pt.transaction_id
        JOIN
    products p ON p.id = pt.product_id
WHERE
    t.declined = 0
GROUP BY p.id , p.product_name
ORDER BY NumbTimes_sold DESC;


