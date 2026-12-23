<?php

class DuitkuPopStatusModuleFrontController extends ModuleFrontController
{
  public $ssl = true;
  public $display_column_left = false;
  public function initContent()
  {
    //parent::initContent();

    $duitkupop = new DuitkuPop();
    $merchantcode = Configuration::get('DUITKU_MERCHANT_CODE');
    $apikey = Configuration::get('DUITKU_API_KEY');
    $endpoint = Configuration::get('DUITKU_ENDPOINT');

    if (!empty($_GET['notify']) && $_GET['notify'] === 'callback') {

      $requiredFields = [
          'signature',
          'amount',
          'merchantOrderId',
          'reference',
          'paymentCode',
          'resultCode',
          'publisherOrderId'
      ];

      foreach ($requiredFields as $field) {
          if (!isset($_POST[$field])) {
              http_response_code(400);
              exit('Missing required parameter');
          }
      }

      $signature = $_POST['signature'];
      $stringToSign = $merchantcode . $_POST['amount'] . $_POST['merchantOrderId'] . $_POST['reference'] . $_POST['paymentCode'] . $_POST['resultCode'] . $_POST['publisherOrderId'];
      $sigantureCheck = hash_hmac('sha256',$stringToSign , $apikey);

      if (hash_equals($sigantureCheck, $signature)) {
        $url = $endpoint . '/api/merchant/transactionStatus';
        $orderId = $_POST['merchantOrderId'];
        $signature = hash_hmac('sha256',$merchantcode . $orderId , $apikey);
        $params = array(
          'merchantCode' => $merchantcode,
          'merchantOrderId' => $orderId,
          'signature' => $signature
        );
        $ch = curl_init();
        curl_setopt($ch, CURLOPT_HTTPHEADER, array(
          'Content-Type: application/json'
        ));
        curl_setopt($ch, CURLOPT_URL, $url);
        curl_setopt($ch, CURLOPT_POST, 1);
        curl_setopt($ch, CURLOPT_POSTFIELDS, json_encode($params));

        // Receive server response ...
        curl_setopt($ch, CURLOPT_RETURNTRANSFER, true);

        $server_output = curl_exec($ch);

        curl_close($ch);

        $respondStatus = json_decode($server_output);
        $result = $duitkupop->statusTransaction($respondStatus);

        http_response_code(200);
        echo $result;
        exit;
      } else {
        echo('Invalid signature');
        exit;
      }
      
    }else {
        echo('Invalid Callback');
        exit;
      }
  }
}
