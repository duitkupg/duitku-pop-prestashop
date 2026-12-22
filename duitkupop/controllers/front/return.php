<?php

session_start();
class DuitkuPopReturnModuleFrontController extends ModuleFrontController {

  public $ssl = true;
  private $order;

  public function postProcess()
  {
    $customer = $this->context->customer;
    PrestaShopLogger::addLog(
        'Duitku return: returnParam ' . $this->returnParams(),
        2
    );

    // 1. Must be logged in (true = a guest checkout session also counts)
    if (!Validate::isLoadedObject($customer) || !$customer->isLogged(true)) {
        $back = $this->context->link->getModuleLink($this->module->name, 'return', $this->returnParams(), true);
        Tools::redirect($this->context->link->getPageLink('authentication', true, null, ['back' => $back]));
    }

    // 2. Load the order from the ID Duitku sent back
    $raw = Tools::getValue('merchantOrderId');
    if (!is_string($raw) || !ctype_digit($raw)) {
        Tools::redirect($this->context->link->getPageLink('index', true));
    }
    $orderId = (int) $raw;
    $order   = new Order($orderId);

    // 3. It must exist AND belong to this customer
    if (!Validate::isLoadedObject($order)
        || (int) $order->id_customer !== (int) $customer->id
        || !hash_equals((string) $order->secure_key, (string) $customer->secure_key)
    ) {
        PrestaShopLogger::addLog(
            'Duitku return: order ' . $orderId . ' does not belong to customer ' . (int) $customer->id,
            2
        );
        Tools::redirect($this->context->link->getPageLink('index', true));
    }

    $this->order = $order;
  }
  public function initContent(){
    $this->display_column_left = false;
    $this->display_column_right = true;

    parent::initContent();

    //check status to database
    $successState = (int) Configuration::get('DUITKU_POP_SUCCESS_STATUS');
    $failureState = (int) Configuration::get('DUITKU_POP_FAILURE_STATUS');
    $current      = (int) $this->order->current_state;

    if ($this->order->hasBeenPaid() || $current === $successState) {
        $paymentStatus = 'success';
    } elseif ($current === $failureState) {
        $paymentStatus = 'failed';
    } else {
        $paymentStatus = 'pending';   // awaiting payment, or the callback hasn't arrived yet
    }

    $this->context->smarty->assign(array(
      'merchantOrderId' => (int) $this->order->id,
      'reference'       => Tools::getValue('reference'),
      'statusCode'      => Tools::getValue('resultCode'), 
      'payment_status' => $paymentStatus, 
      'shop_name' => $this->context->shop->name,
			'this_path' => $this->module->getPathUri(),
    ));

    $this->setTemplate('module:duitkupop/views/templates/front/return.tpl');

  }

  private function returnParams()
  {
      $params = [];
      foreach (['merchantOrderId', 'resultCode', 'reference'] as $key) {
          if (Tools::getIsset($key)) {
              $params[$key] = Tools::getValue($key);
          }
      }
      return $params;
  }
}
