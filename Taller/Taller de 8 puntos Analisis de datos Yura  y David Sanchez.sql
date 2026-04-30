USE `classicmodels`;
-- Punto 1
-- Trayendo unicamente los campos requeridos 
Select firstName, Sum(totalPrice) -- ,count(customerNumber), salesRepEmployeeNumber
From Employees AS E
INNER JOIN (
	SELECT PC.totalPrice, c.customerNumber, c.salesRepEmployeeNumber
	FROM Customers c
	INNER JOIN (
		SELECT (SUM(od.PriceEach * od.quantityOrdered)) AS totalPrice, o.customerNumber
		FROM orders o
		INNER JOIN orderdetails od ON o.orderNumber = od.orderNumber
		GROUP BY o.customerNumber
	) AS PC -- PriceCostumer 
	ON c.customerNumber = PC.customerNumber
	ORDER BY c.customerNumber ASC
) AS COD -- CostumerOrderDetails
ON E.employeeNumber = COD.salesRepEmployeeNumber
Group by COD.salesRepEmployeeNumber
Order By E.employeeNumber ASC;

/*SELECT E.firstName, SUM(od.PriceEach * od.quantityOrdered) AS totalSales
FROM Employees AS E
INNER JOIN Customers AS C ON E.employeeNumber = C.salesRepEmployeeNumber
INNER JOIN Orders AS O ON C.customerNumber = O.customerNumber
INNER JOIN OrderDetails AS OD ON O.orderNumber = OD.orderNumber
GROUP BY E.employeeNumber, E.firstName
ORDER BY E.employeeNumber ASC;
*/

-- Punto 2

/*SELECT country, count(orderNumber)
From Customers C 
inner join Orders O on C.customerNumber = O.CustomerNumber
group by country
order by country;
*/
SELECT c.country, SUM(o.totalAmount) AS total_ventas
FROM customers c
INNER JOIN (
    SELECT customerNumber, SUM(quantityOrdered * priceEach) AS totalAmount
    FROM orders
    INNER JOIN orderdetails ON orders.orderNumber = orderdetails.orderNumber
    GROUP BY customerNumber
) o ON c.customerNumber = o.customerNumber
GROUP BY c.country
ORDER BY c.country ASC;

-- 3
SELECT ProductName, O.productCode, SUM(QuantityOrdered) AS TotalSold
FROM OrderDetails O 
INNER JOIN products p 
	on O.productCode = p.productCode
group by productName
order by TotalSold desc
Limit 5;

-- 4

/*Select productName, ProductLine
FROM products
order by productLine;*/

Select Ps.ProductName, Pl.ProductLine
From Products Ps 
INNER JOIN Productlines Pl
	On Ps.ProductLine = Pl.ProductLine
order by Pl.ProductLine;

-- 5 

/*Calcular el total de ventas por empleado y año:
Obtener el nombre de cada empleado, el año de la 
venta y el total de ventas realizadas por ese empleado en cada año.
 Utiliza una consulta que combine las tablas "employees" y "orders"
 y agrupa los resultados por empleado y año.*/
	
Select LastName, firstName, sum(quantityOrdered*priceEach),YearSales
From OrderDetails OD
inner Join      
    (Select LastName, firstName, YEAR(o.orderDate) AS YearSales, orderNumber
	From Orders o 
	inner Join
		(Select LastName, firstName, customerNumber
		From employees E 
		inner Join customers c 
		on e.employeeNumber = salesRepEmployeeNumber
		order by LastName) AS Employee
	on o.customerNumber = Employee.customerNumber
	order by LastName ASC) AS EY -- Employee Year
on od.OrderNumber = EY.orderNumber
group by lastName, YearSales
order by lastName ASC;

-- 6 Revisar

SELECT c.customerName
FROM customers c
INNER JOIN orders o ON c.customerNumber = o.customerNumber
GROUP BY c.customerNumber, c.customerName
HAVING COUNT(DISTINCT o.country) > 1;

-- 7

SELECT productName
FROM products
WHERE productCode NOT IN (
    SELECT DISTINCT productCode
    FROM orderdetails
);

-- 8
SELECT YEAR(o.orderDate) AS Year, MONTH(o.orderDate) AS Month,SUM(od.quantityOrdered * od.priceEach) AS TotalSales
FROM orders o
INNER JOIN orderdetails od ON o.orderNumber = od.orderNumber
GROUP BY Year, Month;

