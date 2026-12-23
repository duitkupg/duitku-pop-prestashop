{extends "$layout"}
{block name="content"}
<script data-cfasync="false" src="{$library_url}" id="duitku_library_script"></script>
<style>
.flex-container {
  display: flex;
  align-content: center;
  align-items: center;
  justify-content: flex-start;
}

.flex-container > div {
  padding-left: 10px;
}
</style>
<section id="main">
  <header class="page-header">
    <div class="flex-container">
      <div>
        <img src="{$this_path}logo.png" alt="{l s='duitku' mod='duitkupop'}" />
      </div>
      <div>
        <h1>{l s='Duitku Payment' mod='duitkupop'}</h1>
      </div>
    </div>
  </header>
  <section id="content" class="page-content page-cms">
    <a href="#" id='checkout-button' title="{l s='Do Payment!'}" class="btn btn-success"> &nbsp; {l s='Loading Payment..'} </a>
    <div class="block_newsletter">
      <p id='hint-word'></p>
    </div>
  </section>
</section>

<script data-cfasync="false" type="text/javascript">
var libraryDuitkuPopExecute = false;
var libraryDuitkuPop = function(event) {
  if (libraryDuitkuPopExecute) {
    return false;
  }
  libraryDuitkuPopExecute = true;
  var checkoutButton = document.getElementById('checkout-button');
  var hintWord = document.getElementById('hint-word');
  var URL_RETURN = "{$moduleReturnUrl|unescape:'htmlall' nofilter}";
  var REFERENCE_NUMBER = "{$referenceNumber|escape:'htmlall'}";

  var countExecute = 0;
  var checkoutExecuted = false;
  var intervalFunction = 0;

  function executeCheckout(){
    intervalFunction = setInterval(function(){
      try {
        console.log('Duitku payment running.',++countExecute);
        checkout.process(REFERENCE_NUMBER, {
          successEvent: function(result){
            checkoutButton.innerHTML = "Payment Success";
            window.location = URL_RETURN + "?merchantOrderId=" + result.merchantOrderId + "&resultCode=" + result.resultCode + "&reference=" + result.reference;
          },
          pendingEvent: function(result){
            checkoutButton.innerHTML = "Payment Pending";
            window.location = URL_RETURN + "?merchantOrderId=" + result.merchantOrderId + "&resultCode=" + result.resultCode + "&reference=" + result.reference;
          },
          errorEvent: function(result){
            checkoutButton.innerHTML = "Re-Checkout";
            hintWord.innerHTML = "We noticed a problem with your order. Please do re-checkout. If you think this is an error, feel free to contact our expert customer support team."
          },
          closeEvent: function(result){
            checkoutButton.innerHTML = "Payment Close";
          }
        });
        checkoutExecuted = true;
      } catch (e) {
        if (countExecute >= 20) {
          location.reload();
          checkoutButton.innerHTML = "Reloading...";
          return;
        }
      } finally {
        clearInterval(intervalFunction);
      }
    }, 1000);
  };

  var clickCount = 0;
  checkoutButton.innerHTML = '<i class="material-icons">payment</i> &nbsp; {l s="Proceed to Payment"} <i class="material-icons">chevron_right</i>';

  checkoutButton.onclick = function(){
    if (clickCount >= 2) {
      location.reload();
      checkoutButton.innerHTML = 'Reloading...';
      return;
    }
    executeCheckout();
    clickCount++;
  };

  executeCheckout();
};

document.addEventListener("DOMContentLoaded", libraryDuitkuPop);
setTimeout(function(){ console.log('calling'); libraryDuitkuPop(null); }, 30000);
</script>

{/block}
