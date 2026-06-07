
--q1. list top 5 customers by total order amount.
--retrieve the top 5 customers who have spent the most across all sales orders.
--show customerid, customername, and totalspent.

select top 5  c.customerid, c.name as customername, sum(so.totalamount) as total_spent
from customer c
inner join salesorder so on c.customerid = so.customerid
group by c.customerid, c.name
order by total_spent desc;


--q2. find the number of products supplied by each supplier.
--display supplierid, suppliername, and productcount.
--only include suppliers that have more than 10 products.

select s.supplierid, s.name as suppliername, count(distinct pod.productid) as productcount
from supplier s
join purchaseorder po on s.supplierid = po.supplierid
join purchaseorderdetail pod on po.orderid = pod.orderid
group by s.supplierid, s.name
having count(distinct pod.productid) > 10;


--q3. identify products that have been ordered but never returned.
--show productid, productname, and total order quantity.

select p.productid, p.name as productname, sum(sod.quantity) as totalorderquantity
from product p
join salesorderdetail sod on p.productid = sod.productid
where p.productid not in (
    select distinct productid
    from returndetail
)
group by p.productid, p.name;


--q4. for each category, find the most expensive product.
--display categoryid, categoryname, productname, and price. use a subquery to get the max price per category.

select c.categoryid, c.name as categoryname, p.name as productname, p.price
from product p
join category c on p.categoryid = c.categoryid
where p.price = (
    select max(price)
    from product
    where categoryid = p.categoryid
);


--q5. list all sales orders with customer name, product name, category, and supplier.
--for each sales order, display:
--orderid, customername, productname, categoryname, suppliername, and quantity.

select so.orderid, cust.name as customername, p.name as productname, c.name as categoryname, s.name as suppliername, sod.quantity
from salesorder so
join customer cust on so.customerid = cust.customerid
join salesorderdetail sod on so.orderid = sod.orderid
join product p on sod.productid = p.productid
join category c on p.categoryid = c.categoryid
left join purchaseorderdetail pod on p.productid = pod.productid
left join purchaseorder po on pod.orderid = po.orderid
left join supplier s on po.supplierid = s.supplierid;


--q6. find all shipments with details of warehouse, manager, and products shipped.
--display: shipmentid, warehousename, managername, productname, quantityshipped, and trackingnumber.

select sh.shipmentid,
--w.name as warehousename,
e.name as managername, p.name as productname, shd.quantity as quantityshipped, sh.trackingnumber
from shipment sh
join warehouse w on sh.warehouseid = w.warehouseid
join employee e on w.managerid = e.employeeid
join shipmentdetail shd on sh.shipmentid = shd.shipmentid
join product p on shd.productid = p.productid;


-- q7. find the top 3 highest-value orders per customer using rank().
--display customerid, customername, orderid, and totalamount.

select customerid, customername, orderid, totalamount
from (
    select cust.customerid, cust.name as customername, so.orderid, so.totalamount,
    rank() over (partition by so.customerid order by so.totalamount desc) as order_rank
    from salesorder so
    join customer cust on so.customerid = cust.customerid
) as rankedorders
where order_rank <= 3;


--q8. for each product, show its sales history with the previous and next sales quantities
--(based on order date). display productid, productname, orderid, orderdate, quantity, prevquantity, and nextquantity.

select p.productid, p.name as productname, so.orderid, so.orderdate, sod.quantity,
lag(sod.quantity) over (partition by p.productid order by so.orderdate, so.orderid) as prevquantity,
lead(sod.quantity) over (partition by p.productid order by so.orderdate, so.orderid) as nextquantity
from product p
join salesorderdetail sod on p.productid = sod.productid
join salesorder so on sod.orderid = so.orderid;
