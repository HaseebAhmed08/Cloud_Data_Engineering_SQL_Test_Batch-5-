
select top 5
	c.CustomerID,
	sum(so.TotalAmount  * sod.Quantity *  sod.Discount) as Total_spent
from customer c
join salesorder so
on c.CustomerID = so.CustomerID
join salesorderdetail sod
on so.OrderID = sod.OrderID
group by 
c.CustomerID
order by Total_spent desc
