# Backend Socket Events Implementation Guide

## Overview
To enable real-time synchronization across multiple admin systems, the backend needs to emit socket events when orders or payments are updated.

## Required Socket Events

### 1. Order Status Update Event

**Event Name:** `orderStatusUpdated`

**When to emit:** When an order status is updated via the API (e.g., pending → accepted, accepted → preparing, etc.)

**Location:** Order status update API endpoint (e.g., `PATCH /api/orders/:orderId/status`)

**Implementation Example:**

```javascript
// In your order status update controller/route
router.patch('/api/orders/:orderId/status', async (req, res) => {
  try {
    const { orderId } = req.params;
    const { status } = req.body;
    
    // Update order in database
    const updatedOrder = await Order.findByIdAndUpdate(
      orderId,
      { status, updatedAt: new Date() },
      { new: true }
    );
    
    // ✅ EMIT SOCKET EVENT to all connected admin clients
    io.emit('orderStatusUpdated', {
      orderId: updatedOrder._id,
      status: updatedOrder.status,
      updatedAt: updatedOrder.updatedAt
    });
    
    res.json({ success: true, data: updatedOrder });
  } catch (error) {
    res.status(500).json({ success: false, error: error.message });
  }
});
```

---

### 2. Payment Status Update Event

**Event Name:** `paymentStatusUpdated`

**When to emit:** When a payment is approved or rejected via the API

**Location:** 
- Payment approve API endpoint (e.g., `POST /api/payments/:paymentId/approve`)
- Payment reject API endpoint (e.g., `POST /api/payments/:paymentId/reject`)

**Implementation Example:**

```javascript
// In your payment approve controller/route
router.post('/api/payments/:paymentId/approve', async (req, res) => {
  try {
    const { paymentId } = req.params;
    
    // Update payment status in database
    const updatedPayment = await Payment.findByIdAndUpdate(
      paymentId,
      { 
        status: 'approved',
        approvedAt: new Date(),
        updatedAt: new Date()
      },
      { new: true }
    );
    
    // ✅ EMIT SOCKET EVENT to all connected admin clients
    io.emit('paymentStatusUpdated', {
      paymentId: updatedPayment._id,
      status: 'approved',
      updatedAt: updatedPayment.updatedAt
    });
    
    res.json({ success: true, data: updatedPayment });
  } catch (error) {
    res.status(500).json({ success: false, error: error.message });
  }
});

// In your payment reject controller/route
router.post('/api/payments/:paymentId/reject', async (req, res) => {
  try {
    const { paymentId } = req.params;
    const { rejectionReason } = req.body;
    
    // Update payment status in database
    const updatedPayment = await Payment.findByIdAndUpdate(
      paymentId,
      { 
        status: 'rejected',
        rejectionReason,
        rejectedAt: new Date(),
        updatedAt: new Date()
      },
      { new: true }
    );
    
    // ✅ EMIT SOCKET EVENT to all connected admin clients
    io.emit('paymentStatusUpdated', {
      paymentId: updatedPayment._id,
      status: 'rejected',
      rejectionReason: updatedPayment.rejectionReason,
      updatedAt: updatedPayment.updatedAt
    });
    
    res.json({ success: true, data: updatedPayment });
  } catch (error) {
    res.status(500).json({ success: false, error: error.message });
  }
});
```

---

## Testing

### How to Test Real-time Sync:

1. **Setup:**
   - Open admin panel on System 1 (e.g., Chrome browser)
   - Open admin panel on System 2 (e.g., Firefox browser or different computer)
   - Both should be logged in as admin

2. **Test Order Sync:**
   - User places a new order
   - Both systems should show the new order dialog ✅ (already working)
   - On System 1, accept/update the order status
   - System 2 should automatically refresh and the order should disappear from pending list ✅ (new feature)

3. **Test Payment Sync:**
   - User submits a payment
   - Both systems should show the new payment dialog ✅ (already working)
   - On System 1, approve/reject the payment
   - System 2 should automatically refresh and the payment should disappear from pending list ✅ (new feature)

---

## Important Notes

1. **Use `io.emit()` not `socket.emit()`:**
   - `io.emit()` broadcasts to ALL connected clients
   - `socket.emit()` only sends to the current socket connection

2. **Event Names Must Match:**
   - Backend must emit: `orderStatusUpdated` and `paymentStatusUpdated`
   - Frontend is already listening for these exact event names

3. **Minimal Data:**
   - You only need to send minimal data (id, status, timestamp)
   - Frontend will automatically fetch the full updated list

4. **No Breaking Changes:**
   - These are additional socket events
   - Existing API responses remain unchanged
   - Backward compatible with older app versions

---

## Frontend Implementation Status

✅ **Already Implemented:**
- Socket event listeners for `orderStatusUpdated` and `paymentStatusUpdated`
- Automatic list refresh when events are received
- Silent refresh (no loading indicator for better UX)
- Order status count update

⏳ **Waiting for Backend:**
- Backend to emit these socket events when orders/payments are updated

---

## Questions?

If you have any questions about the implementation, please contact the frontend team.
